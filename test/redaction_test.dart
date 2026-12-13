import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:itt632_group_project_mobile_app/models/redaction.dart';
import 'package:itt632_group_project_mobile_app/utils/redaction_validator.dart';
import 'package:itt632_group_project_mobile_app/utils/redaction_processor.dart';

const sample = 'Contact Aina Rahman at aina@example.com or 012-000 0000.';
const name = {'exact_text': 'Aina Rahman', 'type': 'name'};
const email = {'exact_text': 'aina@example.com', 'type': 'email'};
const phone = {'exact_text': '012-000 0000', 'type': 'phone'};
final all = Entity.values.toSet();
List<Redaction> parse(String source, List<Object?> entries) =>
    validateRedactions(jsonEncode({'redactions': entries}), source, all);
void main() {
  test('all three and partial confirmation', () {
    final items = parse(sample, [phone, name, email]);
    expect(items.every((m) => !m.isSelected), true);
    items[1].isSelected = true;
    expect(
      redact(sample, items),
      'Contact Aina Rahman at [EMAIL] or 012-000 0000.',
    );
    for (final m in items) {
      m.isSelected = true;
    }
    expect(redact(sample, items), 'Contact [NAME] at [EMAIL] or [PHONE].');
  });
  test('repeated and duplicate', () {
    const source =
        'Aina Rahman will lead the workshop. Please contact Aina Rahman at aina@example.com.';
    final items = parse(source, [name, name, email]);
    expect(items, hasLength(3));
    items.first.isSelected = items.last.isSelected = true;
    expect(
      redact(source, items),
      '[NAME] will lead the workshop. Please contact Aina Rahman at [EMAIL].',
    );
  });
  test('empty and fenced', () {
    const source = 'The campus library will close at 5 PM on Friday.';
    expect(parse(source, []), isEmpty);
    expect(
      validateRedactions('```json\n{"redactions":[]}\n```', source, all),
      isEmpty,
    );
  });
  test('malformed JSON, schema and unselected types', () {
    for (final raw in [
      '{',
      '[]',
      '{}',
      '{"redactions":null}',
      'text {"redactions":[]}',
    ]) {
      expect(() => validateRedactions(raw, sample, all), throwsFormatException);
    }
    expect(
      () => validateRedactions(
        jsonEncode({
          'redactions': [name],
        }),
        sample,
        {Entity.email},
      ),
      throwsFormatException,
    );
  });
  test('invalid entries reject entire result', () {
    for (final value in [
      null,
      {},
      1,
      {'type': 'name'},
      {...name, 'type': 3},
      {...name, 'type': 'address'},
      {...name, 'exact_text': false},
      {...name, 'exact_text': '  '},
      {...name, 'exact_text': 'aina Rahman'},
      {...name, 'exact_text': 'Unknown'},
      {...name, 'type': 'phone'},
      {...name, 'exact_text': 'Aina'},
    ]) {
      expect(() => parse(sample, [name, value]), throwsFormatException);
    }
  });
  test('overlap and stale offsets rejected locally', () {
    final items = parse(sample, [name])..first.isSelected = true;
    expect(() => redact(' $sample', items), throwsFormatException);
    items.add(Redaction('Rahman', Entity.name, 13)..isSelected = true);
    expect(() => redact(sample, items), throwsFormatException);
  });
}
