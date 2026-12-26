import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../api.dart';
import 'generator_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<dynamic>> generators;
  final search = TextEditingController();
  String type = '';
  int page = 1;

  @override
  void initState() {
    super.initState();
    generators = load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<List<dynamic>> load() async {
    final params = <String>[
      'page=$page',
      'limit=50',
      if (search.text.trim().isNotEmpty) 'q=${Uri.encodeComponent(search.text.trim())}',
      if (type.isNotEmpty) 'type=$type',
    ].join('&');
    final response = await Api.get('generators.php?$params');
    if (response.statusCode != 200) throw Exception('Server returned ${response.statusCode}');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['items'] as List<dynamic>? ?? [];
  }

  void reload() {
    setState(() {
      page = 1;
      generators = load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('မီးစက်များ')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: search,
              onSubmitted: (_) => reload(),
              decoration: InputDecoration(
                hintText: 'KZM No, brand, model...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(onPressed: reload, icon: const Icon(Icons.arrow_forward)),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              for (final entry in const {'':'အားလုံး', 'sale':'ရောင်းရန်', 'rent':'ငှားရန်', 'want_to_sell':'ရောင်းချလိုသော'}.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: type == entry.key,
                    onSelected: (_) {
                      type = entry.key;
                      reload();
                    },
                  ),
                ),
            ]),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: generators,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
                final items = snapshot.data ?? [];
                if (items.isEmpty) return const Center(child: Text('မီးစက် မတွေ့ပါ'));
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index] as Map<String, dynamic>;
                    final image = item['image_url']?.toString();
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: InkWell(
                        onTap: item['id'] == null
                            ? null
                            : () => Navigator.push(context, MaterialPageRoute(builder: (_) => GeneratorDetailScreen(id: item['id']))),
                        child: ListTile(
                          leading: image != null && image.isNotEmpty
                              ? Image.network(image, width: 64, fit: BoxFit.cover)
                              : const SizedBox(width: 64, child: Icon(Icons.image)),
                          title: Text(item['title']?.toString() ?? item['gen_brand']?.toString() ?? '-'),
                          subtitle: Text('KZM ${item['kzm_no'] ?? '-'} • ${item['rated_kva'] ?? ''}'),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
