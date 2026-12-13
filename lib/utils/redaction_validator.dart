import 'dart:convert';

import '../models/redaction.dart';

List<Redaction> validateRedactions(
  String content,
  String source,
  Set<Entity> selected,
) {
  final raw = content.trim();
  final fence = RegExp(
    r'^```(?:json)?[ \t]*\r?\n([\s\S]*?)\r?\n[ \t]*```$',
    caseSensitive: false,
  ).firstMatch(raw);
  final data = jsonDecode(fence?.group(1) ?? raw);
  if (data is! Map || data['redactions'] is! List) {
    throw const FormatException();
  }
  final byText = <String, Entity>{};
  for (final entry in data['redactions']) {
    if (entry is! Map) throw const FormatException();
    final text = entry['exact_text'], kind = entry['type'];
    if (text is! String || text.trim().isEmpty || kind is! String) {
      throw const FormatException();
    }
    final type = selected.asNameMap()[kind];
    if (type == null || (byText.containsKey(text) && byText[text] != type)) {
      throw const FormatException();
    }
    byText[text] = type;
  }
  // Each distinct literal yields unique offsets. Advance by one to catch self-overlaps.
  final matches = <Redaction>[];
  for (final entry in byText.entries) {
    var index = source.indexOf(entry.key);
    if (index < 0) throw const FormatException();
    while (index >= 0) {
      matches.add(Redaction(entry.key, entry.value, index));
      index = source.indexOf(entry.key, index + 1);
    }
  }
  matches.sort((a, b) => a.startIndex.compareTo(b.startIndex));
  for (var i = 1; i < matches.length; i++) {
    if (matches[i].startIndex < matches[i - 1].endIndex) {
      throw const FormatException();
    }
  }
  return matches;
}
