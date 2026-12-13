import '../ui.dart';
import '../services/gemma_service.dart';
import '../models/redaction.dart';
import 'settings.dart';
import 'notice.dart';

IconData symbol(Entity e) => switch (e) {
  Entity.name => Icons.person_outline,
  Entity.email => Icons.alternate_email,
  Entity.phone => Icons.phone_outlined,
};

class Home extends StatelessWidget {
  const Home(this.service, {super.key});
  final GemmaService service;
  @override
  Widget build(BuildContext context) => PageBody('InvisiText', [
    panel(
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: mint, size: 46),
          SizedBox(height: 22),
          Text(
            'Protect information before you share.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              height: 1.12,
              letterSpacing: -.8,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'AI-assisted redaction review for sample notices',
            style: TextStyle(color: mint, fontSize: 16),
          ),
        ],
      ),
      color: navy,
    ),
    action('New Review', Icons.add, () => openPage(context, Notice(service))),
    OutlinedButton.icon(
      onPressed: () => openPage(context, Settings(service)),
      icon: const Icon(Icons.tune),
      label: const Text('Server Settings'),
    ),
    const Text('What can I mask?', style: heading),
    const Text(
      'Enter a fictional notice. AI suggests matches, you choose what to hide, then preview and copy the result.',
      style: body,
    ),
    for (final e in Entity.values)
      panel(
        Row(
          children: [
            CircleAvatar(
              backgroundColor: pale,
              foregroundColor: ink,
              child: Icon(symbol(e)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                e.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              e.mask,
              style: const TextStyle(color: ink, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    const Center(
      child: Text(
        'ITT632  •  Mobile Cloud Computing',
        style: TextStyle(color: muted),
      ),
    ),
  ]);
}
