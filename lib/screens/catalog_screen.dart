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

  @override
  void initState() {
    super.initState();
    generators = load();
  }

  Future<List<dynamic>> load() async {
    final response = await Api.get('generators.php');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['items'] as List<dynamic>? ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('မီးစက်များ')),
      body: FutureBuilder<List<dynamic>>(
        future: generators,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
          final items = snapshot.data ?? [];
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index] as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: InkWell(
                  onTap: item['id'] == null
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => GeneratorDetailScreen(id: item['id'])),
                          ),
                  child: ListTile(
                    title: Text(item['gen_brand']?.toString() ?? item['brand']?.toString() ?? '-'),
                    subtitle: Text('KZM ${item['kzm_no'] ?? '-'} • ${item['rated_kva'] ?? ''}'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
