import 'package:material_ui/material_ui.dart';

import 'shell.dart';

void main() => runApp(const KzmApp());

class KzmApp extends StatelessWidget {
  const KzmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ko Zaw Mg မီးစက်',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF59E0B)),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1F3A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFF59E0B).withValues(alpha: 0.25),
        ),
        useMaterial3: true,
      ),
      home: const Shell(),
    );
  }
}
