import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> clearSessions(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userName');
    await prefs.remove('adminToken');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved sessions cleared')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(children: [
        const ListTile(leading: Icon(Icons.api), title: Text('API server'), subtitle: Text(apiBaseUrl)),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Clear saved sessions'),
          onTap: () => clearSessions(context),
        ),
      ]),
    );
  }
}
