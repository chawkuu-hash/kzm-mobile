import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../api.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final Map<String, TextEditingController> controllers = {
    for (final key in const ['ac_1', 'ac_15', 'ac_2', 'ac_25', 'ac_3', 'mt_1', 'mt_15', 'mt_2', 'mt_25', 'mt_3', 'extra_kw'])
      key: TextEditingController(),
  };
  Map<String, dynamic>? result;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> calculate() async {
    setState(() {
      busy = true;
      error = null;
      result = null;
    });
    try {
      final body = {
        for (final entry in controllers.entries)
          entry.key: int.tryParse(entry.value.text.trim()) ?? 0,
      };
      final response = await Api.post('calculator.php', body);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        throw Exception(data['message'] ?? data['error'] ?? 'တွက်ချက်ခြင်း မအောင်မြင်ပါ');
      }
      setState(() => result = data);
    } catch (e) {
      setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final acKeys = const ['ac_1', 'ac_15', 'ac_2', 'ac_25', 'ac_3'];
    final motorKeys = const ['mt_1', 'mt_15', 'mt_2', 'mt_25', 'mt_3'];
    return Scaffold(
      appBar: AppBar(title: const Text('KVA တွက်ချက်ရန်')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('ပစ္စည်းအရေအတွက်ထည့်ပါ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _QuantityGrid(title: 'Aircon', keys: acKeys, labels: const ['1 HP', '1.5 HP', '2 HP', '2.5 HP', '3 HP'], controllers: controllers),
          const SizedBox(height: 12),
          _QuantityGrid(title: 'Motor', keys: motorKeys, labels: const ['1 HP', '1.5 HP', '2 HP', '2.5 HP', '3 HP'], controllers: controllers),
          const SizedBox(height: 12),
          TextField(
            controller: controllers['extra_kw'],
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'အပို KW', hintText: '0'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : calculate,
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white),
            child: busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('KVA တွက်မည်'),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, style: const TextStyle(color: Colors.red)),
          ],
          if (result != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Running KW: ${result!['running_kw'] ?? '-'}'),
                  Text('အကြံပြု KVA: ${result!['recommended_kva'] ?? '-'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('လိုက်ဖက်သော မီးစက်: ${result!['matches_count'] ?? 0}'),
                ]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuantityGrid extends StatelessWidget {
  const _QuantityGrid({required this.title, required this.keys, required this.labels, required this.controllers});
  final String title;
  final List<String> keys;
  final List<String> labels;
  final Map<String, TextEditingController> controllers;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(keys.length, (index) => SizedBox(
              width: 100,
              child: TextField(
                controller: controllers[keys[index]],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: labels[index], hintText: '0'),
              ),
            )),
          ),
        ]),
      ),
    );
  }
}
