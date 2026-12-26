import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';

class AdminGeneratorUploadScreen extends StatefulWidget {
  const AdminGeneratorUploadScreen({super.key, required this.token});

  final String token;

  @override
  State<AdminGeneratorUploadScreen> createState() => _AdminGeneratorUploadScreenState();
}

class _AdminGeneratorUploadScreenState extends State<AdminGeneratorUploadScreen> {
  final controllers = <String, TextEditingController>{};
  final fieldNames = const [
    'kzm_no', 'gen_brand', 'gen_country_make', 'gen_model', 'gen_serial_no', 'price',
    'fuel_tank_capacity', 'fuel_consumption', 'running_hours', 'dimension', 'weight', 'sound_level',
    'eng_brand', 'eng_country_make', 'eng_model', 'eng_serial_no', 'eng_cylinder',
    'eng_governor_type', 'eng_horse_power', 'eng_rpm', 'eng_aspiration', 'eng_cooling_system',
    'alt_brand', 'alt_country_make', 'alt_model', 'alt_serial_no', 'alt_type', 'phase_type',
    'rated_kva', 'rated_kw', 'rated_current', 'frequency', 'power_factor',
    'ctrl_start_up_type', 'ctrl_brand', 'ctrl_country_make', 'ctrl_model', 'ctrl_supply_voltage',
    'aircon_1hp', 'aircon_1_5hp', 'aircon_2hp', 'aircon_2_5hp', 'aircon_3hp',
    'motor_1hp', 'motor_1_5hp', 'motor_2hp', 'motor_2_5hp', 'motor_3hp', 'appliances',
  ];
  String status = 'In Stock';
  String listingType = 'ရောင်း / ငှား';
  XFile? photo;
  bool busy = false;
  String? message;

  @override
  void initState() {
    super.initState();
    for (final name in fieldNames) {
      controllers[name] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController c(String name) => controllers[name]!;

  void fillSample() {
    const sample = <String, String>{
      'kzm_no': '638', 'gen_brand': 'Cummins', 'gen_country_make': 'India',
      'fuel_tank_capacity': '50 L', 'fuel_consumption': '3 L/hr at 70% Load',
      'dimension': '6\'11" x 3\'1" x 3\'11"', 'weight': '0.8 ton', 'sound_level': '75 dB(A)',
      'eng_brand': 'Cummins', 'eng_country_make': 'India', 'eng_model': 'X2.5-G2',
      'eng_serial_no': 'F92566', 'eng_cylinder': '3 Cylinder', 'eng_governor_type': 'MFI',
      'eng_horse_power': '25 hp', 'eng_rpm': '1500 r.p.m',
      'alt_brand': 'Stamford', 'alt_country_make': 'UK', 'alt_model': 'PI044G1',
      'alt_serial_no': '341351', 'alt_type': 'Brushless', 'phase_type': '3 Phase',
      'rated_kva': '20 KVA', 'rated_kw': '16 KW', 'rated_current': '54 A (18 A)',
      'frequency': '50 Hz', 'power_factor': '0.8 P.F',
      'ctrl_start_up_type': 'Controller', 'ctrl_brand': 'DSE', 'ctrl_country_make': 'UK',
      'ctrl_model': 'DSE 4520', 'ctrl_supply_voltage': '12 V - DC',
      'aircon_1hp': '8', 'aircon_1_5hp': '6', 'aircon_2hp': '4', 'aircon_2_5hp': '2', 'aircon_3hp': '2',
      'motor_1hp': '8', 'motor_1_5hp': '6', 'motor_2hp': '4', 'motor_2_5hp': '2', 'motor_3hp': '2',
    };
    setState(() {
      for (final name in fieldNames) {
        c(name).text = sample[name] ?? '';
      }
      message = 'KZM-638 နမူနာဖြည့်ပြီးပါပြီ။';
    });
  }

  Future<void> choosePhoto(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 85);
      if (picked != null) setState(() => photo = picked);
    } catch (_) {
      if (mounted) setState(() => message = 'Photo ရွေးမရပါ။');
    }
  }

  Future<void> submit() async {
    if (c('gen_brand').text.trim().isEmpty) {
      setState(() => message = 'Brand ထည့်ပါ။');
      return;
    }
    setState(() { busy = true; message = null; });
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$apiBaseUrl/admin.php?action=generator_save'));
      request.headers['Authorization'] = 'Bearer ${widget.token}';
      request.headers['Accept'] = 'application/json';
      for (final name in fieldNames) {
        final value = c(name).text.trim();
        if (value.isNotEmpty) request.fields[name] = value;
      }
      request.fields['status'] = status;
      request.fields['listing_type'] = listingType;
      if (photo != null) request.files.add(await http.MultipartFile.fromPath('photo', photo!.path));
      final response = await http.Response.fromStream(await request.send());
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(data['message'] ?? data['error'] ?? 'Upload failed');
      }
      setState(() => message = 'မီးစက်တင်ပြီးပါပြီ။');
    } catch (e) {
      setState(() => message = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(String name, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(controller: c(name), decoration: InputDecoration(labelText: label)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('မီးစက်တင်ရန်')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OutlinedButton.icon(onPressed: fillSample, icon: const Icon(Icons.auto_fix_high), label: const Text('KZM-638 နမူနာဖြည့်ရန်')),
          const SizedBox(height: 12),
          ExpansionTile(initiallyExpanded: true, title: const Text('အခြေခံအချက်အလက်'), children: [
            field('kzm_no', 'KZM No'), field('gen_brand', 'Brand *'), field('gen_country_make', 'Country Make'),
            field('gen_model', 'Generator Model'), field('gen_serial_no', 'Serial No'), field('price', 'Price'),
            field('fuel_tank_capacity', 'Fuel Tank'), field('fuel_consumption', 'Fuel Consumption'),
            field('running_hours', 'Running Hours'), field('dimension', 'Dimension'), field('weight', 'Weight'), field('sound_level', 'Sound Level'),
          ]),
          ExpansionTile(title: const Text('Engine'), children: [
            field('eng_brand', 'Brand'), field('eng_country_make', 'Country'), field('eng_model', 'Model'), field('eng_serial_no', 'Serial No'),
            field('eng_cylinder', 'Cylinder'), field('eng_governor_type', 'Governor'), field('eng_horse_power', 'Horse Power'),
            field('eng_rpm', 'RPM'), field('eng_aspiration', 'Aspiration'), field('eng_cooling_system', 'Cooling'),
          ]),
          ExpansionTile(title: const Text('Alternator'), children: [
            field('alt_brand', 'Brand'), field('alt_country_make', 'Country'), field('alt_model', 'Model'), field('alt_serial_no', 'Serial No'),
            field('alt_type', 'Type'), field('phase_type', 'Phase'), field('rated_kva', 'Rated KVA'), field('rated_kw', 'Rated KW'),
            field('rated_current', 'Rated Current'), field('frequency', 'Frequency'), field('power_factor', 'Power Factor'),
          ]),
          ExpansionTile(title: const Text('Control'), children: [
            field('ctrl_start_up_type', 'Start-Up'), field('ctrl_brand', 'Brand'), field('ctrl_country_make', 'Country'),
            field('ctrl_model', 'Model'), field('ctrl_supply_voltage', 'Supply Voltage'),
          ]),
          ExpansionTile(title: const Text('ဝန်အားပမာဏ'), children: [
            field('aircon_1hp', 'Aircon 1 HP'), field('aircon_1_5hp', 'Aircon 1.5 HP'), field('aircon_2hp', 'Aircon 2 HP'),
            field('aircon_2_5hp', 'Aircon 2.5 HP'), field('aircon_3hp', 'Aircon 3 HP'),
            field('motor_1hp', 'Motor 1 HP'), field('motor_1_5hp', 'Motor 1.5 HP'), field('motor_2hp', 'Motor 2 HP'),
            field('motor_2_5hp', 'Motor 2.5 HP'), field('motor_3hp', 'Motor 3 HP'), field('appliances', 'ပစ္စည်းများ'),
          ]),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'In Stock', child: Text('In Stock')),
              DropdownMenuItem(value: 'Rented', child: Text('Rented')),
              DropdownMenuItem(value: 'Sold', child: Text('Sold')),
            ],
            onChanged: (value) => setState(() => status = value ?? 'In Stock'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: listingType,
            decoration: const InputDecoration(labelText: 'Listing type'),
            items: const [
              DropdownMenuItem(value: 'ရောင်း / ငှား', child: Text('ရောင်း / ငှား')),
              DropdownMenuItem(value: 'ရောင်းရန်', child: Text('ရောင်းရန်')),
              DropdownMenuItem(value: 'ငှားရန်', child: Text('ငှားရန်')),
            ],
            onChanged: (value) => setState(() => listingType = value ?? 'ရောင်း / ငှား'),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => choosePhoto(ImageSource.camera), icon: const Icon(Icons.photo_camera), label: const Text('ပုံရိုက်ရန်'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(onPressed: () => choosePhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library), label: const Text('Gallery'))),
          ]),
          if (photo != null) Image.file(File(photo!.path), height: 180, fit: BoxFit.cover),
          const SizedBox(height: 20),
          FilledButton(onPressed: busy ? null : submit, child: busy ? const CircularProgressIndicator() : const Text('မီးစက်တင်ရန်')),
          if (message != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(message!)),
        ],
      ),
    );
  }
}
