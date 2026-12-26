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
  final bio = TextEditingController();
  String? token;
  Map<String, dynamic>? user;
  List<dynamic> favorites = [];
  List<dynamic> inquiries = [];
  bool signUp = false;
  bool busy = false;
  String? message;

  @override
  void initState() {
    super.initState();
    restore();
  }

  @override
  void dispose() {
    identifier.dispose();
    password.dispose();
    fullName.dispose();
    phone.dispose();
    email.dispose();
    location.dispose();
    bio.dispose();
    super.dispose();
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('token');
    if (saved == null) return;
    setState(() => token = saved);
    await loadData();
  }

  Future<void> loadData() async {
    if (token == null) return;
    setState(() => busy = true);
    try {
      final profileResponse = await Api.get('profile.php', token: token);
      final favoritesResponse = await Api.get('favorites.php', token: token);
      final inquiriesResponse = await Api.get('inquiries.php', token: token);
      final profile = jsonDecode(profileResponse.body) as Map<String, dynamic>;
      final favoriteData = jsonDecode(favoritesResponse.body) as Map<String, dynamic>;
      final inquiryData = jsonDecode(inquiriesResponse.body) as Map<String, dynamic>;
      if (profileResponse.statusCode != 200) throw Exception(profile['message'] ?? profile['error'] ?? 'Profile load failed');
      final profileUser = profile['user'] is Map ? Map<String, dynamic>.from(profile['user'] as Map) : <String, dynamic>{};
      setState(() {
        user = profileUser;
        favorites = favoriteData['items'] is List ? favoriteData['items'] as List : const [];
        inquiries = inquiryData['items'] is List ? inquiryData['items'] as List : const [];
        fullName.text = profileUser['full_name']?.toString() ?? '';
        phone.text = profileUser['phone']?.toString() ?? '';
        email.text = profileUser['email']?.toString() ?? '';
        location.text = profileUser['location']?.toString() ?? '';
        bio.text = profileUser['bio']?.toString() ?? '';
      });
    } catch (e) {
      setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submitAuth() async {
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
      if ((response.statusCode != 200 && response.statusCode != 201) || data['token'] == null) {
        throw Exception(data['message'] ?? data['error'] ?? 'Authentication failed');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token'].toString());
      setState(() => token = data['token'].toString());
      await loadData();
    } catch (e) {
      setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> logout() async {
    if (token != null) {
      await Api.post('auth.php?action=logout', {}, token: token);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userName');
    setState(() {
      token = null;
      user = null;
      favorites = [];
      inquiries = [];
    });
  }

  Future<void> saveProfile() async {
    setState(() => busy = true);
    try {
      final response = await Api.post('profile.php', {
        'full_name': fullName.text.trim(),
        'phone': phone.text.trim(),
        'email': email.text.trim(),
        'location': location.text.trim(),
        'bio': bio.text.trim(),
      }, token: token);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) throw Exception(data['message'] ?? data['error'] ?? 'Update failed');
      setState(() => message = 'Profile ပြင်ဆင်ပြီးပါပြီ။');
      await loadData();
    } catch (e) {
      setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (token == null) return _auth(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(user?['full_name']?.toString() ?? 'Profile'),
          actions: [IconButton(onPressed: loadData, icon: const Icon(Icons.refresh)), IconButton(onPressed: logout, icon: const Icon(Icons.logout))],
          bottom: const TabBar(tabs: [Tab(text: 'အချက်အလက်'), Tab(text: 'Favorites'), Tab(text: 'Inquiries')]),
        ),
        body: busy
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [_profileTab(), _favoritesTab(), _inquiriesTab()]),
      ),
    );
  }

  Widget _auth(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('အကောင့်')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(signUp ? 'အကောင့်ဖွင့်ရန်' : 'အကောင့်ဝင်ရန်', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (signUp) ...[
            TextField(controller: fullName, decoration: const InputDecoration(labelText: 'Full name')),
            const SizedBox(height: 12),
            TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone')),
            const SizedBox(height: 12),
            TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            TextField(controller: location, decoration: const InputDecoration(labelText: 'Location')),
          ] else
            TextField(controller: identifier, decoration: const InputDecoration(labelText: 'Phone / Email')),
          const SizedBox(height: 12),
          TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
          const SizedBox(height: 16),
          FilledButton(onPressed: busy ? null : submitAuth, child: busy ? const CircularProgressIndicator() : Text(signUp ? 'Sign Up' : 'Login')),
          TextButton(onPressed: () => setState(() => signUp = !signUp), child: Text(signUp ? 'Login' : 'Sign Up')),
          if (message != null) Text(message!, style: const TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _profileTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(controller: fullName, decoration: const InputDecoration(labelText: 'အမည်')),
        const SizedBox(height: 12),
        TextField(controller: phone, decoration: const InputDecoration(labelText: 'ဖုန်း')),
        const SizedBox(height: 12),
        TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
        const SizedBox(height: 12),
        TextField(controller: location, decoration: const InputDecoration(labelText: 'နေရာ')),
        const SizedBox(height: 12),
        TextField(controller: bio, maxLines: 3, decoration: const InputDecoration(labelText: 'Bio')),
        const SizedBox(height: 16),
        FilledButton(onPressed: saveProfile, child: const Text('သိမ်းမည်')),
        if (message != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(message!)),
      ],
    );
  }

  Widget _favoritesTab() {
    if (favorites.isEmpty) return const Center(child: Text('Favorite မီးစက် မရှိပါ'));
    return ListView.builder(
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final item = favorites[index] is Map ? Map<String, dynamic>.from(favorites[index] as Map) : <String, dynamic>{};
        return ListTile(title: Text(item['title']?.toString() ?? item['gen_brand']?.toString() ?? '-'), subtitle: Text(item['rated_kva']?.toString() ?? ''));
      },
    );
  }

  Widget _inquiriesTab() {
    if (inquiries.isEmpty) return const Center(child: Text('မေးမြန်းချက် မှတ်တမ်း မရှိပါ'));
    return ListView.builder(
      itemCount: inquiries.length,
      itemBuilder: (context, index) {
        final item = inquiries[index] is Map ? Map<String, dynamic>.from(inquiries[index] as Map) : <String, dynamic>{};
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(item['inquiry_type']?.toString() ?? '-'),
            subtitle: Text('${item['customer_name'] ?? ''}\nStatus: ${item['status'] ?? '-'}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
