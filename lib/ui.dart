import 'package:flutter/material.dart';
export 'package:flutter/material.dart';

const navy = Color(0xff0f172a),
    teal = Color(0xff0d9488),
    ink = Color(0xff086960),
    mint = Color(0xff5eead4),
    pale = Color(0xffccfbf1),
    muted = Color(0xff475569),
    red = Color(0xffdc2626);
final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
final appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xfff8fafc),
  colorScheme: ColorScheme.fromSeed(
    seedColor: teal,
  ).copyWith(primary: ink, surface: Colors.white, onSurface: navy, error: red),
  appBarTheme: const AppBarTheme(
    centerTitle: false,
    backgroundColor: Color(0xfff8fafc),
    foregroundColor: navy,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(minimumSize: const Size(0, 54), shape: shape),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 50),
      shape: shape,
    ),
  ),
);
const heading = TextStyle(
  fontSize: 21,
  fontWeight: FontWeight.w700,
  letterSpacing: -.5,
);
const body = TextStyle(fontSize: 16, height: 1.55, color: muted);
Future<void> openPage(BuildContext context, Widget screen) async {
  FocusScope.of(context).unfocus();
  await Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => screen),
  );
}

class PageBody extends StatelessWidget {
  const PageBody(this.title, this.items, {super.key, this.actions});
  final String title;
  final List<Widget> items;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: heading),
      actions: actions,
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: items.length,
            itemBuilder: (_, i) => items[i],
            separatorBuilder: (_, i) => const SizedBox(height: 16),
          ),
        ),
      ),
    ),
  );
}

Widget panel(Widget child, {Color color = Colors.white}) => Card(
  margin: EdgeInsets.zero,
  shape: shape,
  color: color,
  shadowColor: const Color(0x3364748b),
  elevation: 3,
  child: Padding(padding: const EdgeInsets.all(18), child: child),
);
Widget action(String label, IconData icon, VoidCallback? tap) =>
    FilledButton.icon(onPressed: tap, icon: Icon(icon), label: Text(label));
Widget feedbackBox(String message, {bool error = true}) => panel(
  Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        error ? Icons.error_outline : Icons.check_circle_outline,
        color: error ? red : ink,
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          message,
          style: TextStyle(color: error ? const Color(0xff991b1b) : ink),
        ),
      ),
    ],
  ),
  color: error ? const Color(0xfffef2f2) : pale,
);
Widget busy(String label) => Semantics(
  liveRegion: true,
  child: Column(
    children: [
      const LinearProgressIndicator(),
      const SizedBox(height: 12),
      Text(label),
    ],
  ),
);
