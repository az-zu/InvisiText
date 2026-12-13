import 'package:flutter/services.dart';

import '../ui.dart';
import '../models/redaction.dart';
import '../services/gemma_service.dart';
import 'notice.dart';

// Shift offsets by the length change of each earlier replacement.
// Literal placeholders already in the input must stay unhighlighted.
Widget highlighted(
  String text,
  List<Redaction> matches, {
  bool revised = false,
}) {
  final spans = <TextSpan>[];
  int cursor = 0, shift = 0;
  for (final m in matches) {
    final start = m.startIndex + shift;
    final length = revised ? m.type.mask.length : m.exactText.length;
    spans.add(TextSpan(text: text.substring(cursor, start)));
    cursor = start + length;
    spans.add(
      TextSpan(
        text: text.substring(start, cursor),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: revised ? Colors.white : navy,
          backgroundColor: revised ? ink : pale,
        ),
      ),
    );
    shift += length - m.exactText.length;
  }
  spans.add(TextSpan(text: text.substring(cursor)));
  return panel(
    Text.rich(
      TextSpan(children: spans),
      style: body.copyWith(color: navy, height: 1.8),
    ),
  );
}

class Preview extends StatelessWidget {
  const Preview(
    this.service,
    this.source,
    this.revised,
    this.chosen, {
    super.key,
  });
  final GemmaService service;
  final String source, revised;
  final List<Redaction> chosen;
  Future<void> copy(BuildContext context) async {
    String message = 'Redacted notice copied.';
    try {
      await Clipboard.setData(ClipboardData(text: revised));
    } on PlatformException {
      message = 'Unable to copy. Please try again.';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => PageBody('Final Preview', [
    feedbackBox(
      '${chosen.length} confirmed redactions${chosen.isEmpty ? " • Notice unchanged" : ""}',
      error: false,
    ),
    const Text('Revised notice', style: heading),
    highlighted(revised, chosen, revised: true),
    const Text(
      'AI may miss personal information. Manually review the final notice before sharing.',
      style: body,
    ),
    action('Copy Redacted Notice', Icons.copy, () => copy(context)),
    const Text('Original notice', style: heading),
    panel(Text(source, style: body)),
    OutlinedButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.edit_outlined),
      label: const Text('Edit Review'),
    ),
    TextButton(
      onPressed: () => Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => Notice(service)),
        (route) => route.isFirst,
      ),
      child: const Text('Start New Review'),
    ),
  ]);
}
