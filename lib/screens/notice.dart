import 'package:flutter/services.dart';

import '../ui.dart';
import '../models/redaction.dart';
import '../services/gemma_service.dart';
import 'settings.dart';
import 'review.dart';

const sample = 'Contact Aina Rahman at aina@example.com or 012-000 0000.';

class Notice extends StatefulWidget {
  const Notice(this.service, {super.key});
  final GemmaService service;
  @override
  State<Notice> createState() => _NoticeState();
}

class _NoticeState extends State<Notice> {
  final controller = TextEditingController();
  final types = Entity.values.toSet();
  bool loading = false;
  String? error;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void change(String value) {
    if (mounted && !loading) {
      setState(() {
        controller.text = value;
        error = null;
      });
    }
  }

  Future<void> paste() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text != null) {
        change(data!.text!);
        return;
      }
    } on PlatformException catch (_) {}
    if (mounted && !loading) {
      setState(() => error = 'Could not paste. Copy a fictional notice first.');
    }
  }

  Future<void> analyze() async {
    if (loading) return;
    FocusScope.of(context).unfocus();
    final source = controller.text;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final matches = await widget.service.analyze(source, types.toSet());
      if (mounted) {
        await openPage(context, Review(widget.service, source, matches));
      }
    } on Failure catch (e) {
      error = e.message;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> settings() async {
    await openPage(context, Settings(widget.service));
    if (mounted) setState(() => error = null);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return PageBody('New Review', [
        panel(
          Column(
            children: [
              const Icon(Icons.policy_outlined, size: 52, color: ink),
              const SizedBox(height: 24),
              busy('Analyzing your notice…'),
              const SizedBox(height: 12),
              const Text('Laptop A may take up to 3 minutes.', style: body),
            ],
          ),
        ),
      ]);
    }
    return PageBody(
      'New Review',
      [
        const Text(
          'Use fictional data only. Your notice will be sent to the configured AI server.',
          style: body,
        ),
        TextField(
          controller: controller,
          minLines: 4,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
          onChanged: (_) => setState(() => error = null),
          decoration: InputDecoration(
            labelText: 'Sample notice',
            alignLabelWithHint: true,
            hintText: 'Enter or paste a notice',
            counterText: '${controller.text.characters.length} characters',
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: paste,
              icon: const Icon(Icons.content_paste),
              label: const Text('Paste'),
            ),
            TextButton.icon(
              onPressed: () => change(''),
              icon: const Icon(Icons.clear),
              label: const Text('Clear'),
            ),
            TextButton(
              onPressed: () => change(sample),
              child: const Text('Load Sample Notice'),
            ),
          ],
        ),
        const Text('Look for', style: heading),
        Wrap(
          spacing: 8,
          children: [
            for (final e in Entity.values)
              FilterChip(
                label: Text(e.label),
                selected: types.contains(e),
                selectedColor: pale,
                onSelected: (v) => setState(() {
                  error = null;
                  v ? types.add(e) : types.remove(e);
                }),
              ),
          ],
        ),
        if (error != null) feedbackBox(error!),
        action(
          error == null ? 'Analyze Notice' : 'Retry',
          Icons.manage_search,
          analyze,
        ),
        TextButton.icon(
          onPressed: settings,
          icon: const Icon(Icons.tune),
          label: const Text('Server Settings'),
        ),
      ],
      actions: [
        IconButton(
          onPressed: settings,
          tooltip: 'Configure server',
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }
}
