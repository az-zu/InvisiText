import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:itt632_group_project_mobile_app/main.dart';
import 'package:itt632_group_project_mobile_app/models/server_config.dart';
import 'package:itt632_group_project_mobile_app/services/gemma_service.dart';

void main() {
  testWidgets('retry then approve and edit a match', (tester) async {
    var calls = 0;
    final service = GemmaService(
      config: const ServerConfig(token: 'test-only'),
      clientFactory: () => MockClient((_) async {
        if (calls++ == 0) {
          return http.Response(
            '{"choices":[{"message":{"content":"bad"}}]}',
            200,
          );
        }
        return http.Response(
          r'{"choices":[{"message":{"content":"{\"redactions\":[{\"type\":\"name\",\"exact_text\":\"Aina Rahman\"}]}"}}]}',
          200,
        );
      }),
    );
    await tester.pumpWidget(InvisiText(service: service));
    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.scrollUntilVisible(
        target,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('New Review');
    await tap('Load Sample Notice');
    await tap('Analyze Notice');
    expect(find.textContaining('Invalid model result'), findsOneWidget);
    await tap('Retry');
    await tap('Select All');
    await tap('Confirm Redactions');
    expect(
      find.text(
        'Contact [NAME] at aina@example.com or 012-000 0000.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tap('Edit Review');
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      true,
    );
    await tap('Edit Notice');
    expect(find.text('Analyze Notice'), findsOneWidget);
  });
}
