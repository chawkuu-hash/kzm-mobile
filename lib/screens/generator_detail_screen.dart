import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../api.dart';

class GeneratorDetailScreen extends StatefulWidget {
  const GeneratorDetailScreen({super.key, required this.id});

  final dynamic id;

  @override
  State<GeneratorDetailScreen> createState() => _GeneratorDetailScreenState();
}

class _GeneratorDetailScreenState extends State<GeneratorDetailScreen> {
  late Future<Map<String, dynamic>> detail;

  @override
  void initState() {
    super.initState();
    detail = load();
  }

  Future<Map<String, dynamic>> load() async {
    final response = await Api.get('generator_detail.php?id=${widget.id}');
    if (response.statusCode != 200) throw Exception('Server returned ${response.statusCode}');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('မီးစက်အချက်အလက်')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
          final data = snapshot.data ?? {};
          final generator = data['generator'] is Map
              ? Map<String, dynamic>.from(data['generator'] as Map)
              : <String, dynamic>{};
          if (generator.isEmpty) return const Center(child: Text('မီးစက်အချက်အလက် မရှိပါ။'));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Header(generator: generator),
              const SizedBox(height: 16),
              _SpecTable(title: 'GENERATOR INFORMATION', rows: [
                ['Brand / Country', '${generator['gen_brand'] ?? '-'} (${generator['gen_country_make'] ?? '-'})'],
                ['Model / Serial No', '${generator['gen_model'] ?? '-'} / ${generator['gen_serial_no'] ?? '-'}'],
                ['Running Hours', '${generator['running_hours'] ?? '-'}'],
                ['Fuel Tank / Consumption', '${generator['fuel_tank_capacity'] ?? '-'} / ${generator['fuel_consumption'] ?? '-'}'],
                ['Dimension (L x W x H)', '${generator['dimension'] ?? '-'}'],
                ['Weight / Sound Level', '${generator['weight'] ?? '-'} / ${generator['sound_level'] ?? '-'}'],
              ]),
              const SizedBox(height: 12),
              _SpecTable(title: 'ENGINE', rows: [
                ['Brand / Country', '${generator['eng_brand'] ?? '-'} (${generator['eng_country_make'] ?? '-'})'],
                ['Model / Serial No', '${generator['eng_model'] ?? '-'} / ${generator['eng_serial_no'] ?? '-'}'],
                ['Cylinder / Governor', '${generator['eng_cylinder'] ?? '-'} / ${generator['eng_governor_type'] ?? '-'}'],
                ['Horse Power / RPM', '${generator['eng_horse_power'] ?? '-'} / ${generator['eng_rpm'] ?? '-'}'],
                ['Aspiration / Cooling', '${generator['eng_aspiration'] ?? '-'} / ${generator['eng_cooling_system'] ?? '-'}'],
              ]),
              const SizedBox(height: 12),
              _SpecTable(title: 'ALTERNATOR', rows: [
                ['Brand / Country', '${generator['alt_brand'] ?? '-'} (${generator['alt_country_make'] ?? '-'})'],
                ['Model / Serial No', '${generator['alt_model'] ?? '-'} / ${generator['alt_serial_no'] ?? '-'}'],
                ['Type / Phase', '${generator['alt_type'] ?? '-'} / ${generator['phase_type'] ?? '-'}'],
                ['Rated KVA / KW', '${generator['rated_kva'] ?? '-'} / ${generator['rated_kw'] ?? '-'}'],
                ['Current / Frequency / PF', '${generator['rated_current'] ?? '-'} / ${generator['frequency'] ?? '-'} / ${generator['power_factor'] ?? '-'}'],
              ]),
              const SizedBox(height: 12),
              _SpecTable(title: 'CONTROL PANEL / POWER SUPPLY', rows: [
                ['Start - Up', '${generator['ctrl_start_up_type'] ?? '-'}'],
                ['Brand / Country', '${generator['ctrl_brand'] ?? '-'} (${generator['ctrl_country_make'] ?? '-'})'],
                ['Model', '${generator['ctrl_model'] ?? '-'}'],
                ['Supply Voltage', '${generator['ctrl_supply_voltage'] ?? '-'}'],
              ]),
              const SizedBox(height: 12),
              _LoadCapacity(load: generator['load_capacities']),
              const SizedBox(height: 12),
              _Appliances(items: data['appliances'] is List ? data['appliances'] as List : (generator['appliances'] is List ? generator['appliances'] as List : const [])),
              const SizedBox(height: 16),
              _InquiryCard(generatorId: generator['id'], neededKva: generator['rated_kva']),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.generator});
  final Map<String, dynamic> generator;

  @override
  Widget build(BuildContext context) {
    final image = generator['image_url']?.toString();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 16 / 10,
          child: image != null && image.isNotEmpty
              ? Image.network(image, fit: BoxFit.cover)
              : const ColoredBox(color: Color(0xFFE5E7EB), child: Center(child: Icon(Icons.image))),
        ),
        Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${generator['title'] ?? generator['gen_brand'] ?? '-'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Model: ${generator['gen_model'] ?? '-'} • Country: ${generator['gen_country_make'] ?? '-'}'),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _SummaryBox(title: 'Rated Output', value: '${generator['rated_kva'] ?? '-'} / ${generator['rated_kw'] ?? '-'}'),
            _SummaryBox(title: 'Phase / Current', value: '${generator['phase_type'] ?? '-'} • ${generator['rated_current'] ?? '-'}'),
            _SummaryBox(title: 'Engine', value: '${generator['eng_brand'] ?? '-'} ${generator['eng_model'] ?? ''}'),
            _SummaryBox(title: 'Fuel Tank / Usage', value: '${generator['fuel_tank_capacity'] ?? '-'} • ${generator['fuel_consumption'] ?? '-'}'),
          ]),
        ]),
        ),
      ]),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

class _SpecTable extends StatelessWidget {
  const _SpecTable({required this.title, required this.rows});
  final String title;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334155))),
          const Divider(),
          ...rows.map((row) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 4, child: Text(row[0], style: const TextStyle(color: Colors.black54))),
                  Expanded(flex: 5, child: Text(row[1], textAlign: TextAlign.right)),
                ]),
              )),
        ]),
      ),
    );
  }
}

class _LoadCapacity extends StatelessWidget {
  const _LoadCapacity({required this.load});
  final dynamic load;

  Map<String, dynamic> map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  @override
  Widget build(BuildContext context) {
    final capacities = map(load);
    final aircon = map(capacities['aircon']);
    final motor = map(capacities['motor']);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('မီးခေါက်အား အသုံးပြုနိုင်သော ပမာဏ (Load Capacities)', style: TextStyle(fontWeight: FontWeight.bold)),
          const Divider(),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _CapacityColumn(title: 'Aircon', values: aircon)),
            const SizedBox(width: 8),
            Expanded(child: _CapacityColumn(title: 'Motor', values: motor)),
          ]),
        ]),
      ),
    );
  }
}

class _CapacityColumn extends StatelessWidget {
  const _CapacityColumn({required this.title, required this.values});
  final String title;
  final Map<String, dynamic> values;

  @override
  Widget build(BuildContext context) {
    const labels = {'1hp': '1 HP', '1_5hp': '1.5 HP', '2hp': '2 HP', '2_5hp': '2.5 HP', '3hp': '3 HP'};
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ...labels.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(entry.value),
                Text('${values[entry.key] ?? '-'}'),
              ]),
            )),
      ]),
    );
  }
}

class _Appliances extends StatelessWidget {
  const _Appliances({required this.items});
  final List items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('အသုံးပြုရန် သင့်လျော်သော နေရာများ / ပစ္စည်းများ', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: items.map((item) => Chip(label: Text('$item'))).toList()),
        ]),
      ),
    );
  }
}

class _InquiryCard extends StatefulWidget {
  const _InquiryCard({required this.generatorId, required this.neededKva});

  final dynamic generatorId;
  final dynamic neededKva;

  @override
  State<_InquiryCard> createState() => _InquiryCardState();
}

class _InquiryCardState extends State<_InquiryCard> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final location = TextEditingController();
  final message = TextEditingController();
  String inquiryType = 'ဝယ်ယူရန်';
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    location.dispose();
    message.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('အမည်နှင့် ဖုန်းနံပါတ် ထည့်ပါ။')));
      return;
    }
    setState(() => busy = true);
    try {
      final formKind = inquiryType == 'ငှားရမ်းရန်'
          ? 'rent'
          : inquiryType == 'ရောင်းချရန်'
              ? 'sell'
              : 'sale';
      final response = await Api.post('inquiries.php', {
        'form_kind': formKind,
        if (formKind == 'sale') 'sale_subtype': inquiryType,
        if (formKind == 'rent') 'rental_duration': 'Mobile app inquiry',
        if (formKind == 'sell') 'needed_kva': '${widget.neededKva ?? ''}',
        'customer_name': name.text.trim(),
        'phone': phone.text.trim(),
        'inquiry_type': inquiryType,
        'generator_id': widget.generatorId,
        'location': location.text.trim(),
        'message': message.text.trim(),
      });
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(data['message'] ?? data['error'] ?? 'မေးမြန်းစာ ပို့ခြင်းမအောင်မြင်ပါ။');
      }
      if (!mounted) return;
      name.clear();
      phone.clear();
      location.clear();
      message.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('မေးမြန်းစာ ပို့ပြီးပါပြီ။')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('မျိုးရင်းဆိုင်ရာ မေးမြန်းရန်', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          const Text('အကြောင်းအရာ'),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: inquiryType,
            items: const [
              DropdownMenuItem(value: 'ဝယ်ယူရန်', child: Text('ဝယ်ယူရန် (Buy)')),
              DropdownMenuItem(value: 'ငှားရမ်းရန်', child: Text('ငှားရမ်းရန် (Rent)')),
              DropdownMenuItem(value: 'ရောင်းချရန်', child: Text('ရောင်းချရန် (Sell)')),
              DropdownMenuItem(value: 'လဲလှယ်ရန်', child: Text('လဲလှယ်ရန် (Exchange)')),
            ],
            onChanged: (value) => setState(() => inquiryType = value ?? 'ဝယ်ယူရန်'),
          ),
          const SizedBox(height: 12),
          const Text('အမည် *'),
          const SizedBox(height: 6),
          TextField(controller: name, decoration: const InputDecoration(hintText: 'သင့်အမည် ထည့်ပါ')),
          const SizedBox(height: 12),
          const Text('ဖုန်းနံပါတ် *'),
          const SizedBox(height: 6),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '09-…')),
          const SizedBox(height: 12),
          const Text('မြို့နယ် / လိပ်စာ'),
          const SizedBox(height: 6),
          TextField(controller: location, decoration: const InputDecoration(hintText: 'မြို့နယ်၊ စက်မှုနယ်မြေ')),
          const SizedBox(height: 12),
          const Text('မေးမြန်းချက်'),
          const SizedBox(height: 6),
          TextField(controller: message, maxLines: 4, decoration: const InputDecoration(hintText: 'မေးမြန်းလိုသော အချက်အလက်')),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white),
              onPressed: busy ? null : submit,
              child: busy ? const CircularProgressIndicator() : const Text('မေးမြန်းစာ ပို့မည်'),
            ),
          ),
        ]),
      ),
    );
  }
}
