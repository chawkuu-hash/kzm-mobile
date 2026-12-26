import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final identifier = TextEditingController();
  final password = TextEditingController();
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final location = TextEditingController();
  String? token;
  String? userName;
  bool busy = false;
  bool signUp = false;
  String? message;

  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      token = prefs.getString('token');
      userName = prefs.getString('userName');
    });
  }

  Future<void> login() async {
    setState(() { busy = true; message = null; });
    try {
      final response = await Api.post('auth.php?action=login', {
        'identifier': identifier.text.trim(),
        'password': password.text,
        'device_name': 'Android',
      });
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 || data['token'] == null) {
        throw Exception(data['message'] ?? data['error'] ?? 'Login failed');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token'].toString());
      await prefs.setString('userName', data['user']?['full_name']?.toString() ?? '');
      setState(() { token = data['token'].toString(); userName = data['user']?['full_name']?.toString(); });
    } catch (e) {
      setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userName');
    setState(() { token = null; userName = null; });
  }

  Future<void> submitAuth() async {
    if (signUp) {
      setState(() { busy = true; message = null; });
      try {
        final response = await Api.post('auth.php?action=signup', {
          'full_name': fullName.text.trim(),
          'phone': phone.text.trim(),
          'email': email.text.trim(),
          'location': location.text.trim(),
          'password': password.text,
          'device_name': 'Android',
        });
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (response.statusCode != 200 && response.statusCode != 201 || data['token'] == null) {
          throw Exception(data['message'] ?? data['error'] ?? 'Sign up failed');
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token'].toString());
        await prefs.setString('userName', data['user']?['full_name']?.toString() ?? fullName.text.trim());
        setState(() {
          token = data['token'].toString();
          userName = data['user']?['full_name']?.toString() ?? fullName.text.trim();
        });
      } catch (e) {
        setState(() => message = '$e');
      } finally {
        if (mounted) setState(() => busy = false);
      }
    } else {
      await login();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('အကောင့်')),
      body: token == null
          ? ListView(padding: const EdgeInsets.all(24), children: [
              if (signUp) ...[
                TextField(controller: fullName, decoration: const InputDecoration(labelText: 'Full name')),
                const SizedBox(height: 12),
                TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone')),
                const SizedBox(height: 12),
                TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 12),
                TextField(controller: location, decoration: const InputDecoration(labelText: 'Location')),
                const SizedBox(height: 12),
              ] else ...[
                TextField(controller: identifier, decoration: const InputDecoration(labelText: 'Phone / Email')),
                const SizedBox(height: 12),
              ],
              TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
              const SizedBox(height: 20),
              FilledButton(onPressed: busy ? null : submitAuth, child: busy ? const CircularProgressIndicator() : Text(signUp ? 'Sign up' : 'Login')),
              TextButton(onPressed: () => setState(() => signUp = !signUp), child: Text(signUp ? 'Login' : 'Sign up')),
              if (message != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(message!)),
            ])
          : Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(userName?.isNotEmpty == true ? userName! : 'Logged in'),
              const SizedBox(height: 16),
              FilledButton(onPressed: logout, child: const Text('Logout')),
            ])),
    );
  }
}
