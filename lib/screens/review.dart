import '../ui.dart';
import '../models/redaction.dart';
import '../services/gemma_service.dart';
import '../utils/redaction_processor.dart';
import 'preview.dart';

class Review extends StatefulWidget {
  const Review(this.service, this.source, this.matches, {super.key});
  final GemmaService service;
  final String source;
  final List<Redaction> matches;
  @override
  State<Review> createState() => _ReviewState();
}

class _ReviewState extends State<Review> {
  List<Redaction> get matches => widget.matches;
  void select(bool value) => setState(() {
    for (final m in matches) {
      m.isSelected = value;
    }
  });
  void confirm() {
    try {
      final revised = redact(widget.source, matches);
      openPage(
        context,
        Preview(
          widget.service,
          widget.source,
          revised,
          matches.where((m) => m.isSelected).toList(),
        ),
      );
    } on FormatException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Matches conflict or have changed. Go back and analyze again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = matches.where((m) => m.isSelected).length;
    return PageBody('Redaction Review', [
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${matches.length} validated ${matches.length == 1 ? "match" : "matches"}',
              style: heading.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                for (final e in Entity.values)
                  Text(
                    '${e.label}  ${matches.where((m) => m.type == e).length}',
                    style: const TextStyle(color: mint),
                  ),
              ],
            ),
          ],
        ),
        color: navy,
      ),
      const Text('Original notice', style: heading),
      highlighted(widget.source, matches),
      if (matches.isEmpty)
        const Text(
          'No matches returned. AI may have missed personal information. Check the original manually before sharing.',
          style: body,
        )
      else ...[
        const Text(
          'Choose each match to mask. Highlighted text stays visible unless selected.',
          style: body,
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => select(true),
              child: const Text('Select All'),
            ),
            TextButton(
              onPressed: () => select(false),
              child: const Text('Deselect All'),
            ),
          ],
        ),
        for (final (i, m) in matches.indexed)
          Card(
            margin: EdgeInsets.zero,
            shape: shape,
            child: CheckboxListTile(
              shape: shape,
              controlAffinity: ListTileControlAffinity.leading,
              value: m.isSelected,
              onChanged: (v) => setState(() => m.isSelected = v!),
              title: Text(m.exactText),
              subtitle: Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    backgroundColor: pale,
                    label: Text(m.type.name.toUpperCase()),
                  ),
                  Text('Match ${i + 1}'),
                ],
              ),
            ),
          ),
      ],
      Text(
        '$count selected • ${matches.length - count} left visible',
        style: body,
      ),
      action('Confirm Redactions', Icons.check_circle_outline, confirm),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Edit Notice'),
      ),
    ]);
  }
}
