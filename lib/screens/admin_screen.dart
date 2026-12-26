import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';
import 'admin_generator_upload_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final username = TextEditingController();
  final password = TextEditingController();
  final search = TextEditingController();
  String? token;
  Map<String, dynamic>? dashboard;
  List<dynamic> generatorItems = [];
  List<dynamic> inquiryItems = [];
  List<dynamic> userItems = [];
  bool busy = false;
  String? message;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    restore();
  }

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    search.dispose();
    super.dispose();
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('adminToken');
    if (saved != null) {
      setState(() => token = saved);
      await loadDashboard();
    }
  }

  Future<void> login() async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final response = await Api.post('admin.php?action=login', {
        'username': username.text.trim(),
        'password': password.text,
      });
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 || data['token'] == null) {
        throw Exception(data['message'] ?? data['error'] ?? 'Login failed');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('adminToken', data['token'].toString());
      setState(() => token = data['token'].toString());
      await loadDashboard();
    } catch (e) {
      setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> loadDashboard() async {
    if (token == null) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final response = await Api.get('admin.php?action=dashboard', token: token);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) throw Exception(data['message'] ?? data['error'] ?? 'Dashboard failed');
      final catalog = await Api.get('generators.php?limit=50');
      final catalogData = jsonDecode(catalog.body) as Map<String, dynamic>;
      final inquiries = await Api.get('admin.php?action=inquiries', token: token);
      final inquiryData = jsonDecode(inquiries.body) as Map<String, dynamic>;
      final users = await Api.get('admin.php?action=users', token: token);
      final userData = jsonDecode(users.body) as Map<String, dynamic>;
      setState(() {
        dashboard = data;
        generatorItems = catalogData['items'] is List ? catalogData['items'] as List : const [];
        inquiryItems = inquiryData['items'] is List ? inquiryData['items'] as List : const [];
        userItems = userData['items'] is List ? userData['items'] as List : const [];
      });
    } catch (e) {
      setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('adminToken');
    setState(() {
      token = null;
      dashboard = null;
      generatorItems = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (token == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F7FB),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(children: [
                Image.asset('assets/kzm_logo.jpeg', height: 140, fit: BoxFit.contain),
                const SizedBox(height: 8),
                const Text('Admin Portal', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0B1F3A))),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(children: [
                      TextField(controller: username, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), labelText: 'Username')),
                      const SizedBox(height: 12),
                      TextField(controller: password, obscureText: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), labelText: 'Password')),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white),
                          onPressed: busy ? null : login,
                          child: busy ? const CircularProgressIndicator() : const Text('Admin Login'),
                        ),
                      ),
                      if (message != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(message!)),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
    }

    final stats = dashboard?['stats'] is Map
        ? Map<String, dynamic>.from(dashboard!['stats'] as Map)
        : <String, dynamic>{};
    final total = stats['generators'] ?? stats['total_generators'] ?? generatorItems.length;
    final inStock = stats['in_stock'] ?? generatorItems.where((e) => e is Map && e['status'] == 'In Stock').length;
    final inquiries = stats['inquiries'] ?? stats['total_inquiries'] ?? 0;
    final users = stats['users'] ?? stats['registered_users'] ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminGeneratorUploadScreen(token: token!))),
            child: const Text('မီးစက်တင်ရန်', style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
          ),
          IconButton(onPressed: loadDashboard, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
          IconButton(onPressed: logout, icon: const Icon(Icons.logout), tooltip: 'Logout'),
        ],
      ),
      body: busy
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (message != null) Text(message!, style: const TextStyle(color: Colors.red)),
                  LayoutBuilder(builder: (context, constraints) {
                    final count = constraints.maxWidth > 900 ? 4 : 2;
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: count,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: constraints.maxWidth > 900 ? 2.2 : 1.5,
                      children: [
                        _Metric(title: 'စုစုပေါင်း မီးစက်', value: '$total', note: 'ကatalog'),
                        _Metric(title: 'ရရှိနိုင် (In Stock)', value: '$inStock', note: 'In Stock'),
                        _Metric(title: 'ငှားရန်/ရောင်းချသိပ်', value: '$inquiries', note: 'မေးမြန်းမှု'),
                        _Metric(title: 'မှတ်ပုံတင် အသုံးပြုသူ', value: '$users', note: 'Registered'),
                      ],
                    );
                  }),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      _TabButton(label: 'မီးစက်တင် (${generatorItems.length})', selected: tab == 0, onTap: () => setState(() => tab = 0)),
                      _TabButton(label: 'မေးမြန်းမှု', selected: tab == 1, onTap: () => setState(() => tab = 1)),
                      _TabButton(label: 'အသုံးပြုသူ', selected: tab == 2, onTap: () => setState(() => tab = 2)),
                      _TabButton(label: 'Overview', selected: tab == 3, onTap: () => setState(() => tab = 3)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  if (tab == 0) _GeneratorManager(items: generatorItems, search: search)
                  else if (tab == 1)
                    _AdminInquiries(items: inquiryItems)
                  else if (tab == 2)
                    _AdminUsers(items: userItems)
                  else
                    const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Overview'))),
                ],
              ),
            ),
    );
  }
}

class _AdminInquiries extends StatelessWidget {
  const _AdminInquiries({required this.items});
  final List<dynamic> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('မေးမြန်းမှု မရှိပါ')));
    return Column(
      children: items.map((raw) {
        final item = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
        return Card(
          child: ListTile(
            title: Text('${item['inquiry_type'] ?? '-'} • ${item['customer_name'] ?? '-'}'),
            subtitle: Text('Phone: ${item['phone'] ?? '-'}\nStatus: ${item['status'] ?? '-'}'),
            isThreeLine: true,
          ),
        );
      }).toList(),
    );
  }
}

class _AdminUsers extends StatelessWidget {
  const _AdminUsers({required this.items});
  final List<dynamic> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('အသုံးပြုသူ မရှိပါ')));
    return Column(
      children: items.map((raw) {
        final item = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
        return Card(
          child: ListTile(
            title: Text(item['full_name']?.toString() ?? '-'),
            subtitle: Text('${item['phone'] ?? '-'} • ${item['status'] ?? '-'}'),
          ),
        );
      }).toList(),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.title, required this.value, required this.note});
  final String title;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: const Border(left: BorderSide(color: Color(0xFFF59E0B), width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(title, style: const TextStyle(fontSize: 12)),
        Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        Text(note, style: const TextStyle(fontSize: 10, color: Colors.black54)),
      ]),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilledButton(
        style: FilledButton.styleFrom(backgroundColor: selected ? const Color(0xFF0B1F3A) : Colors.white, foregroundColor: selected ? Colors.white : const Color(0xFF334155)),
        onPressed: onTap,
        child: Text(label),
      ),
    );
  }
}

class _GeneratorManager extends StatelessWidget {
  const _GeneratorManager({required this.items, required this.search});
  final List<dynamic> items;
  final TextEditingController search;

  Map<String, dynamic> item(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  @override
  Widget build(BuildContext context) {
    final query = search.text.trim().toLowerCase();
    final filtered = items.where((raw) {
      final row = item(raw);
      if (query.isEmpty) return true;
      return '${row['kzm_no']} ${row['gen_brand']} ${row['gen_model']}'.toLowerCase().contains(query);
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('မီးစက် စီမံခန့်ခွဲမှု', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: search,
            onChanged: (_) => (context as Element).markNeedsBuild(),
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'KZM / Brand / Model'),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 18,
              columns: const [
                DataColumn(label: Text('Photo')),
                DataColumn(label: Text('KZM No')),
                DataColumn(label: Text('Brand / Model')),
                DataColumn(label: Text('KVA / Phase')),
                DataColumn(label: Text('Listing')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: filtered.map((raw) {
                final row = item(raw);
                final image = row['image_url']?.toString();
                return DataRow(cells: [
                  DataCell(SizedBox(width: 52, height: 52, child: image != null && image.isNotEmpty ? Image.network(image, fit: BoxFit.cover) : const Icon(Icons.image))),
                  DataCell(Text('${row['kzm_no'] ?? '-'}')),
                  DataCell(SizedBox(width: 130, child: Text('${row['gen_brand'] ?? '-'}\n${row['gen_model'] ?? ''}'))),
                  DataCell(Text('${row['rated_kva'] ?? '-'}\n${row['phase_type'] ?? '-'}')),
                  DataCell(DropdownButton<String>(
                    value: (row['listing_type']?.toString().isNotEmpty ?? false) ? row['listing_type'].toString() : 'ရောင်း / ငှား',
                    items: const [
                      DropdownMenuItem(value: 'ရောင်း / ငှား', child: Text('ရောင်း / ငှား')),
                      DropdownMenuItem(value: 'ရောင်းရန်', child: Text('ရောင်းရန်')),
                      DropdownMenuItem(value: 'ငှားရန်', child: Text('ငှားရန်')),
                    ],
                    onChanged: (_) {},
                  )),
                  DataCell(DropdownButton<String>(
                    value: (row['status']?.toString().isNotEmpty ?? false) ? row['status'].toString() : 'In Stock',
                    items: const [
                      DropdownMenuItem(value: 'In Stock', child: Text('In Stock')),
                      DropdownMenuItem(value: 'Rented', child: Text('Rented')),
                      DropdownMenuItem(value: 'Sold', child: Text('Sold')),
                    ],
                    onChanged: (_) {},
                  )),
                  DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(onPressed: () {}, icon: const Icon(Icons.copy, size: 18)),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.edit, size: 18)),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.delete, color: Colors.red, size: 18)),
                  ])),
                ]);
              }).toList(),
            ),
          ),
        ]),
      ),
    );
  }
}
