import 'screens/home.dart';
import 'ui.dart';
import 'services/gemma_service.dart';

void main() => runApp(InvisiText());

class InvisiText extends StatelessWidget {
  InvisiText({super.key, GemmaService? service})
    : service = service ?? GemmaService();
  final GemmaService service;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'InvisiText',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: Home(service),
  );
}
