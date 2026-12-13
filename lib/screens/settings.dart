import '../ui.dart';
import '../models/server_config.dart';
import '../services/gemma_service.dart';

class Settings extends StatefulWidget {
  const Settings(this.service, {super.key});
  final GemmaService service;
  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  late final url = TextEditingController(text: widget.service.config.url);
  late final model = TextEditingController(text: widget.service.config.model);
  late final token = TextEditingController(text: widget.service.config.token);
  bool testing = false, success = false;
  String? message;
  @override
  void dispose() {
    url.dispose();
    model.dispose();
    token.dispose();
    super.dispose();
  }

  Future<void> submit(bool test) async {
    final config = ServerConfig(
      url: url.text.trim(),
      token: token.text.trim(),
      model: model.text.trim(),
    );
    setState(() {
      success = false;
      message = config.problem;
    });
    if (message != null) return;
    if (!test) {
      widget.service.config = config;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved for this session.')),
      );
      return;
    }
    setState(() => testing = true);
    try {
      await widget.service.testConnection(config);
      success = true;
      message =
          'Connected. Authentication succeeded and the model is available.';
    } on Failure catch (e) {
      message = e.message;
    }
    if (mounted) setState(() => testing = false);
  }

  Widget field(
    String label,
    TextEditingController controller, {
    bool secret = false,
  }) => TextField(
    controller: controller,
    enabled: !testing,
    obscureText: secret,
    enableSuggestions: false,
    autocorrect: false,
    enableIMEPersonalizedLearning: false,
    onChanged: (_) => setState(() => message = null),
    decoration: InputDecoration(labelText: label),
  );
  @override
  Widget build(BuildContext context) => PageBody('Server Settings', [
    const Text('Private AI service', style: heading),
    const Text(
      'Connect to Tailscale first. Only enter your token for a trusted server. Settings stay in memory until the app process ends.',
      style: body,
    ),
    field('Service URL', url),
    field('API token', token, secret: true),
    field('Model name', model),
    if (message != null) feedbackBox(message!, error: !success),
    if (testing) busy('Checking access and model availability…'),
    OutlinedButton.icon(
      onPressed: testing ? null : () => submit(true),
      icon: const Icon(Icons.wifi_tethering),
      label: const Text('Test Connection'),
    ),
    action('Save Settings', Icons.check, testing ? null : () => submit(false)),
  ]);
}
