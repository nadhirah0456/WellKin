import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

class CaregiverRecordDetailScreen extends StatefulWidget {
  final int caregiverId;

  const CaregiverRecordDetailScreen({super.key, required this.caregiverId});

  @override
  State<CaregiverRecordDetailScreen> createState() =>
      _CaregiverRecordDetailScreenState();
}

class _CaregiverRecordDetailScreenState
    extends State<CaregiverRecordDetailScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color blue = Color(0xFF3049F4);

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final codeController = TextEditingController();
  final icController = TextEditingController();
  final specialityController = TextEditingController();
  final languagesController = TextEditingController();

  bool loading = true;
  bool editing = false;
  bool saving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCaregiver();
  }

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    icController.dispose();
    specialityController.dispose();
    languagesController.dispose();
    super.dispose();
  }

  Future<void> loadCaregiver() async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/get_caregiver_details.php'
          '?caregiver_id=${widget.caregiverId}',
        ),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(decoded['message'] ?? 'Unable to load caregiver.');
      }

      final caregiver = Map<String, dynamic>.from(decoded['caregiver']);

      if (!mounted) return;

      setState(() {
        nameController.text = caregiver['name']?.toString() ?? '';
        codeController.text = caregiver['caregiver_code']?.toString() ?? '';
        icController.text = caregiver['ic_number']?.toString() ?? '';
        specialityController.text = caregiver['speciality']?.toString() ?? '';
        languagesController.text = caregiver['languages']?.toString() ?? '';
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = error.toString();
      });
    }
  }

  String? validateIc(String? value) {
    final ic = value?.trim() ?? '';
    if (ic.isEmpty) return 'Please enter IC No.';
    if (!RegExp(r'^\d{12}$').hasMatch(ic)) {
      return 'IC No. must contain exactly 12 digits.';
    }
    return null;
  }

  Future<void> saveCaregiver() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => saving = true);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/save_caregiver.php'),
      );

      request.fields.addAll({
        'caregiver_id': widget.caregiverId.toString(),
        'caregiver_code': codeController.text.trim(),
        'ic_number': icController.text.trim(),
        'name': nameController.text.trim(),
        'speciality': specialityController.text.trim(),
        'languages': languagesController.text.trim(),
      });

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(decoded['message'] ?? 'Update failed.');
      }

      if (!mounted) return;

      setState(() => editing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Caregiver updated successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  InputDecoration decoration() {
    return InputDecoration(
      filled: true,
      fillColor: mint,
      counterText: '',
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget field(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 5),
          TextFormField(
            enabled: editing,
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            decoration: decoration(),
            validator:
                validator ??
                (value) => value == null || value.trim().isEmpty
                    ? 'Please enter $label.'
                    : null,
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text(
                  'Caregiver',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Positioned(
                  left: 8,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: MediaQuery.of(context).size.width * 0.88,
            height: 2,
            color: Colors.black,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            header(),
            if (loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (errorMessage != null)
              Expanded(child: Center(child: Text(errorMessage!)))
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        field('Name', nameController),
                        field('Caregiver ID', codeController),
                        field(
                          'IC No.',
                          icController,
                          keyboardType: TextInputType.number,
                          maxLength: 12,
                          validator: validateIc,
                        ),
                        field('Speciality', specialityController),
                        field('Languages', languagesController),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 110,
                          height: 42,
                          child: FilledButton(
                            onPressed: saving
                                ? null
                                : editing
                                ? saveCaregiver
                                : () {
                                    setState(() => editing = true);
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: blue,
                            ),
                            child: saving
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : Text(editing ? 'Submit' : 'Edit'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
