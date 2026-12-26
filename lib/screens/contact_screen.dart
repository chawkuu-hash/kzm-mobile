import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../api.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final location = TextEditingController();
  final message = TextEditingController();
  final neededKva = TextEditingController();
  final price = TextEditingController();
  String formKind = 'sale';
  bool busy = false;
  String? notice;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    location.dispose();
    message.dispose();
    neededKva.dispose();
    price.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty) {
      setState(() => notice = 'အမည်နှင့် ဖုန်းနံပါတ် ထည့်ပါ။');
      return;
    }
    setState(() {
      busy = true;
      notice = null;
    });
    try {
      final body = <String, dynamic>{
        'form_kind': formKind,
        'customer_name': name.text.trim(),
        'phone': phone.text.trim(),
        'location': location.text.trim(),
        'message': message.text.trim(),
        if (formKind == 'sale') 'sale_subtype': 'ဝယ်ယူရန်',
        if (formKind == 'sell') 'needed_kva': neededKva.text.trim(),
        if (formKind != 'sale') 'budget_or_price': price.text.trim(),
      };
      final response = await Api.post('inquiries.php', body);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(data['message'] ?? data['error'] ?? 'ပေးပို့ခြင်းမအောင်မြင်ပါ');
      }
      setState(() => notice = data['message']?.toString() ?? 'ပေးပို့ပြီးပါပြီ။');
    } catch (e) {
      setState(() => notice = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ဆက်သွယ်ရန်')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Ko Zaw Mg မီးစက်', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('အရောင်း၊ အငှား၊ မီးစက်ရောင်းချလိုမှုနှင့် တုံ့ပြန်မှုများအတွက် စာမျက်နှာ'),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'sale', label: Text('အရောင်း')),
              ButtonSegment(value: 'rent', label: Text('အငှား')),
              ButtonSegment(value: 'sell', label: Text('ရောင်းချရန်')),
            ],
            selected: {formKind},
            onSelectionChanged: (value) => setState(() => formKind = value.first),
          ),
          const SizedBox(height: 16),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'အမည် *')),
          const SizedBox(height: 12),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'ဖုန်းနံပါတ် *')),
          const SizedBox(height: 12),
          TextField(controller: location, decoration: const InputDecoration(labelText: 'လိပ်စာ / နေရာ')),
          if (formKind == 'sell') ...[
            const SizedBox(height: 12),
            TextField(controller: neededKva, decoration: const InputDecoration(labelText: 'Brand / kVA')),
          ],
          if (formKind != 'sale') ...[
            const SizedBox(height: 12),
            TextField(controller: price, decoration: const InputDecoration(labelText: 'သက်ဆိုင်ရာ ငွေပမာဏ')),
          ],
          const SizedBox(height: 12),
          TextField(controller: message, maxLines: 4, decoration: const InputDecoration(labelText: 'မေးမြန်းချက်')),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : submit,
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white),
            child: busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('ပေးပို့မည်'),
          ),
          if (notice != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(notice!)),
        ],
      ),
    );
  }
}
