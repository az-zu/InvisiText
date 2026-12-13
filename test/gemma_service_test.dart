import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:itt632_group_project_mobile_app/services/gemma_service.dart';
import 'package:itt632_group_project_mobile_app/models/server_config.dart';
import 'package:itt632_group_project_mobile_app/models/redaction.dart';

const config = ServerConfig(token: 'test-only', model: 'custom');
GemmaService client(Future<Response> Function(Request) handler) =>
    GemmaService(config: config, clientFactory: () => MockClient(handler));
void main() {
  test('authenticated model check and notice contract', () async {
    final requests = <Request>[];
    const source = '  Zoë "A"\n';
    final service = client((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return Response('{"data":[{"id":"custom"}]}', 200);
      }
      return Response.bytes(
        utf8.encode(
          jsonEncode({
            'choices': [
              {
                'message': {
                  'content': jsonEncode({
                    'redactions': [
                      {'exact_text': 'Zoë', 'type': 'name'},
                    ],
                  }),
                },
              },
            ],
          }),
        ),
        200,
      );
    });
    await service.testConnection(config);
    expect((await service.analyze(source, {Entity.name})).single.startIndex, 2);
    expect(requests.first.url.path, '/api/models');
    expect(requests.last.url.path, '/api/chat/completions');
    for (final request in requests) {
      expect(request.headers['Authorization'], 'Bearer test-only');
    }
    final data = jsonDecode(utf8.decode(requests.last.bodyBytes));
    expect(data['model'], 'custom');
    expect(data['stream'], false);
    expect(jsonDecode(data['messages'][1]['content']), {
      'text': source,
      'mask_types': ['name'],
    });
  });
  for (final code in [401, 403]) {
    test('authentication $code', () async {
      final service = client((_) async => Response('', code));
      await expectLater(
        service.testConnection(config),
        throwsA(same(Failure.auth)),
      );
      expect(Failure.auth.message, contains('Server Settings'));
    });
  }
  test('unreachable and timeout', () async {
    for (final error in [TimeoutException(''), ClientException('')]) {
      await expectLater(
        client((_) async => throw error).analyze('A', {Entity.name}),
        throwsA(same(Failure.network)),
      );
    }
  });
  test('invalid model result', () async {
    for (final body in [
      '{}',
      'bad',
      '{"choices":[{"message":{"content":"bad"}}]}',
    ]) {
      await expectLater(
        client((_) async => Response(body, 200)).analyze('A', {Entity.name}),
        throwsA(same(Failure.invalid)),
      );
    }
  });
  test('invalid configuration and missing model', () async {
    expect(
      const ServerConfig(url: 'http://example.com', token: 'fake').problem,
      isNotNull,
    );
    expect(const ServerConfig().problem, isNotNull);
    await expectLater(
      client((_) async => Response('{"data":[]}', 200)).testConnection(config),
      throwsA(isA<Failure>()),
    );
  });
}
