import '../models/redaction.dart';

String redact(String source, List<Redaction> matches) {
  final chosen = matches.where((m) => m.isSelected).toList()
    ..sort((a, b) => b.startIndex.compareTo(a.startIndex));
  var output = source;
  var boundary = source.length;
  for (final m in chosen) {
    if (m.startIndex < 0 ||
        m.endIndex > boundary ||
        m.exactText.trim().isEmpty ||
        source.substring(m.startIndex, m.endIndex) != m.exactText) {
      throw const FormatException();
    }
    output = output.replaceRange(m.startIndex, m.endIndex, m.type.mask);
    boundary = m.startIndex;
  }
  return output;
}
