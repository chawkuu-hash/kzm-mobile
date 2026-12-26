import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../api.dart';
import 'auth_screen.dart';
import 'generator_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>> home;
  final search = TextEditingController();

  @override
  void initState() {
    super.initState();
    home = load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> load() async {
    final response = await Api.get('home.php');
    if (response.statusCode != 200) throw Exception('Server returned ${response.statusCode}');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  String statValue(Map<String, dynamic> stats, List<String> keys, String fallback) {
    for (final key in keys) {
      if (stats[key] != null) return '${stats[key]}';
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text('Ko Zaw Mg'),
        actions: [
          IconButton(
            tooltip: 'Login / Sign up',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final next = load();
          setState(() {
            home = next;
          });
          await next;
        },
        child: FutureBuilder<Map<String, dynamic>>(
          future: home,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(children: [const SizedBox(height: 200), Center(child: Text('${snapshot.error}'))]);
            }
            final data = snapshot.data ?? {};
            final stats = data['stats'] is Map ? Map<String, dynamic>.from(data['stats'] as Map) : <String, dynamic>{};
            final featured = data['featured'] is List ? data['featured'] as List : const [];
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                _Hero(stats: stats, search: search),
                const SizedBox(height: 24),
                const _SectionTitle(
                  title: 'ဝယ်ရန်၊ ငှားရန်၊ နေရာပြောင်းရန်',
                  subtitle: 'ကိုဇော်မင်း မီးစက် | အမေရိကန်ဒိုင်းစထရိုးလီယံ',
                ),
                const SizedBox(height: 12),
                const _ListingCategories(),
                const SizedBox(height: 28),
                const _SectionTitle(
                  title: 'အစဉ်အဆက် နယ်ပယ်ခွဲ မီးစက်များ',
                  subtitle: 'မီးစက်အမျိုးအစားနှင့် kVA အလိုက် ရွေးချယ်ရန်',
                ),
                const SizedBox(height: 12),
                const _RangeCategories(),
                const SizedBox(height: 28),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(child: _SectionTitle(title: 'လက်ရှိ ဆောင်းပါးမီးစက်များ', subtitle: 'KZM မီးစက် အရောင်း/ငှား စာရင်း')),
                      Icon(Icons.arrow_forward, color: Color(0xFFF59E0B)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _FeaturedGrid(items: featured),
                const SizedBox(height: 28),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: _QuickLinks()),
                const SizedBox(height: 18),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: _KvaBanner()),
                const SizedBox(height: 32),
                const _Footer(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.stats, required this.search});

  final Map<String, dynamic> stats;
  final TextEditingController search;

  String value(List<String> keys, String fallback) {
    for (final key in keys) {
      if (stats[key] != null) return '${stats[key]}';
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 46, 16, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF07172D), Color(0xFF123A78), Color(0xFF07172D)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF173D75), borderRadius: BorderRadius.circular(20)),
            child: const Text('မီးစက်ဝယ်၊ငှား၊အလဲလှယ်', style: TextStyle(color: Colors.white70, fontSize: 11)),
          ),
          const SizedBox(height: 18),
          const Text.rich(TextSpan(children: [
            TextSpan(text: 'Ko Zaw Mg ', style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
            TextSpan(text: 'မီးစက်', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ]), style: TextStyle(fontSize: 31)),
          const Text('Second ရောင်း • ဝယ် • ငှား', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text(
            'Secondhand generator များကို KZM brand, Cummins, Denyo နှင့်တကွ စစ်ဆေးဝယ်ယူနိုင်ပါသည်။',
            style: TextStyle(color: Colors.white70, height: 1.45),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: TextField(
              controller: search,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'KZM No, brand, model...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            )),
            const SizedBox(width: 8),
            FilledButton(onPressed: () {}, style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.black87), child: const Text('ရှာဖွေ')),
          ]),
          const SizedBox(height: 18),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2,
            children: [
              _StatCard(icon: Icons.bolt, value: value(['generators', 'total_generators'], '48+'), label: 'မီးစက်ဦးရေ'),
              _StatCard(icon: Icons.engineering, value: value(['brands', 'brand_count'], '29+'), label: 'အမှတ်တံဆိပ်'),
              _StatCard(icon: Icons.speed, value: '3–100', label: 'KVA အမျိုးအစား'),
              _StatCard(icon: Icons.camera_alt, value: value(['photos', 'photo_count'], '41'), label: 'ပုံများ'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        Icon(icon, color: const Color(0xFFF59E0B)),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(value, style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 19, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ])),
      ]),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );
  }
}

class _ListingCategories extends StatelessWidget {
  const _ListingCategories();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('shopping_bag', 'နောက်ခံ မီးစက်များ', 'အမေရိကန်ဒိုင်နမို မီးစက်'),
      ('sell', 'လက်ရှိမီးစက်များ', 'ရောင်းရန်/ငှားရန် မီးစက်'),
      ('sync', 'ကန်ထရိုး မီးစက်များ', 'Consignment မီးစက်'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: items.map((item) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border(left: BorderSide(color: item.$1 == 'sync' ? Colors.green : const Color(0xFFF59E0B), width: 3))),
        child: Row(children: [
          const SizedBox(width: 6),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(item.$3, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ])),
        ]),
      )).toList()),
    );
  }
}

class _RangeCategories extends StatelessWidget {
  const _RangeCategories();

  @override
  Widget build(BuildContext context) {
    const ranges = [('အိမ်သုံး / ချို့(3 – 15 KVA)', 'Home, Yanmar, Shindaiwa'), ('လူပေ / စီးပွားရေး (20 – 30 KVA)', 'Cummins, Denyo, Airman'), ('စက်မှု / မဟာပိုင် (40 – 100 KVA)', 'Cummins, 100kVA, Kohler')];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: ranges.map((range) => Card(
        child: ListTile(
          leading: const Icon(Icons.electrical_services, color: Color(0xFFF59E0B)),
          title: Text(range.$1),
          subtitle: Text(range.$2),
        ),
      )).toList()),
    );
  }
}

class _FeaturedGrid extends StatelessWidget {
  const _FeaturedGrid({required this.items});
  final List items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Featured generators မရှိသေးပါ။'));
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index] is Map ? Map<String, dynamic>.from(items[index] as Map) : <String, dynamic>{};
        final image = item['image_url']?.toString();
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: item['id'] == null
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GeneratorDetailScreen(id: item['id']),
                      ),
                    ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: image != null && image.isNotEmpty
                  ? Image.network(image, fit: BoxFit.cover, width: double.infinity)
                  : const ColoredBox(color: Color(0xFFE5E7EB), child: Center(child: Icon(Icons.image))),
            ),
            Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item['gen_brand']?.toString() ?? item['brand']?.toString() ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('KZM ${item['kzm_no'] ?? '-'}', style: const TextStyle(fontSize: 12)),
              Text(item['rated_kva']?.toString() ?? '', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ])),
            ]),
          ),
        );
      },
    );
  }
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks();

  @override
  Widget build(BuildContext context) {
    const links = [
      ('Sell/load', 'မီးစက်အရောင်း၊ အငှား'),
      ('Exchange', 'လဲလှယ် / Consignment'),
      ('Report', 'KZM Spec report'),
    ];
    return Column(children: links.map((link) => Card(child: ListTile(title: Text(link.$1), subtitle: Text(link.$2)))).toList());
  }
}

class _KvaBanner extends StatelessWidget {
  const _KvaBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: const Color(0xFF0B1F3A), borderRadius: BorderRadius.circular(14)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('မီးစက် KVA မည်မျှ လိုအပ်သလဲ?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text('Aircon/Motor အသုံးအများအပြားအတွက် KVA တွက်ချက်ရန်', style: TextStyle(color: Colors.white70)),
      ]),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF07172D),
      padding: const EdgeInsets.all(20),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Ko Zaw Mg မီးစက်', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text('Second ရောင်း • ဝယ် • ငှား', style: TextStyle(color: Color(0xFFF59E0B))),
        SizedBox(height: 16),
        Text('© 2026 Ko Zaw Mg. All rights reserved.', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ]),
    );
  }
}
