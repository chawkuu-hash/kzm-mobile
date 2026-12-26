import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final identifier = TextEditingController();
  final password = TextEditingController();
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final location = TextEditingController();
  bool signUp = false;
  bool obscure = true;
  bool busy = false;
  String? message;

  @override
  void dispose() {
    identifier.dispose();
    password.dispose();
    fullName.dispose();
    phone.dispose();
    email.dispose();
    location.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final response = signUp
          ? await Api.post('auth.php?action=signup', {
              'full_name': fullName.text.trim(),
              'phone': phone.text.trim(),
              'email': email.text.trim(),
              'location': location.text.trim(),
              'password': password.text,
              'device_name': 'Android',
            })
          : await Api.post('auth.php?action=login', {
              'identifier': identifier.text.trim(),
              'password': password.text,
              'device_name': 'Android',
            });
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 && response.statusCode != 201 || data['token'] == null) {
        throw Exception(data['message'] ?? data['error'] ?? 'Authentication failed');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token'].toString());
      await prefs.setString('userName', data['user']?['full_name']?.toString() ?? fullName.text.trim());
      if (!mounted) return;
      setState(() => message = signUp ? 'Sign up ပြီးပါပြီ။' : 'Login အောင်မြင်ပါပြီ။');
    } catch (e) {
      if (mounted) setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: const Color(0xFF0B1F3A), elevation: 0),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(children: [
              Image.asset('assets/kzm_logo.jpeg', height: 150, fit: BoxFit.contain),
              const SizedBox(height: 12),
              Text(signUp ? 'အကောင့်ဖွင့်ရန်' : 'အကောင့်ဝင်ရန်', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0B1F3A))),
              const SizedBox(height: 6),
              Text(signUp ? 'Ko Zaw Mg မီးစက်အတွက် အကောင့်အသစ်ဖန်တီးပါ' : 'Ko Zaw Mg မီးစက်သို့ ပြန်လည်ကြိုဆိုပါသည်', textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 22),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    if (signUp) ...[
                      TextField(controller: fullName, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), labelText: 'Full name')),
                      const SizedBox(height: 12),
                      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(prefixIcon: Icon(Icons.phone_outlined), labelText: 'Phone')),
                      const SizedBox(height: 12),
                      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(prefixIcon: Icon(Icons.email_outlined), labelText: 'Email')),
                      const SizedBox(height: 12),
                      TextField(controller: location, decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined), labelText: 'Location')),
                      const SizedBox(height: 12),
                    ] else ...[
                      TextField(controller: identifier, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), labelText: 'Phone / Email')),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: password,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        labelText: 'Password',
                        suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: busy ? null : submit,
                        child: busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(signUp ? 'Sign Up' : 'Login'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(onPressed: () => setState(() { signUp = !signUp; message = null; }), child: Text(signUp ? 'အကောင့်ရှိပြီးသားလား? Login' : 'အကောင့်မရှိသေးဘူးလား? Sign Up')),
                    if (message != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(message!, textAlign: TextAlign.center)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
