import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AppointmentManagementScreen extends StatefulWidget {
  final int familyRecordsId;
  final String diseaseName;

  const AppointmentManagementScreen({
    super.key,
    required this.familyRecordsId,
    required this.diseaseName,
  });

  @override
  State<AppointmentManagementScreen> createState() =>
      _AppointmentManagementScreenState();
}

class _AppointmentManagementScreenState
    extends State<AppointmentManagementScreen> {
  static const Color mint = Color(0xFFC8EEEA);

  static const Color blue = Color(0xFF3049F4);

  final formKey = GlobalKey<FormState>();

  final typeController = TextEditingController();

  final hospitalController = TextEditingController();

  final personController = TextEditingController();

  final timeController = TextEditingController();

  final dateController = TextEditingController();

  bool saving = false;

  @override
  void dispose() {
    typeController.dispose();
    hospitalController.dispose();
    personController.dispose();
    timeController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> pickTime() async {
    final TimeOfDay? result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (result != null) {
      timeController.text =
          '${result.hour.toString().padLeft(2, '0')}:'
          '${result.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> pickDate() async {
    final DateTime? result = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: DateTime.now(),
    );

    if (result != null) {
      dateController.text =
          '${result.year}-'
          '${result.month.toString().padLeft(2, '0')}-'
          '${result.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> saveAppointment() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      saving = true;
    });

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2/wellkin_api/save_appointment.php'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'family_records_id': widget.familyRecordsId,
          'disease_name': widget.diseaseName,
          'appointment_type': typeController.text.trim(),
          'hospital': hospitalController.text.trim(),
          'person_in_charge': personController.text.trim(),
          'appointment_time': timeController.text.trim(),
          'appointment_date': dateController.text.trim(),
        }),
      );

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to save appointment.'
              : 'Invalid response.',
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  InputDecoration decoration({Widget? suffix}) {
    return InputDecoration(
      filled: true,
      fillColor: mint,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget field(
    String label,
    TextEditingController controller, {
    VoidCallback? onTap,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontFamily: 'Fredoka', fontSize: 12),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            readOnly: onTap != null,
            onTap: onTap,
            decoration: decoration(suffix: suffix),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter $label.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 15, 18, 0),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Center(
                child: Text(
                  'Appointment',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 2.3, color: Colors.black),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        child: Column(
          children: [
            header(),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        field('Appointment Type', typeController),
                        field('Hospital', hospitalController),
                        field('Person in charge', personController),
                        field(
                          'Time',
                          timeController,
                          onTap: pickTime,
                          suffix: const Icon(Icons.alarm_rounded),
                        ),
                        field(
                          'Date',
                          dateController,
                          onTap: pickDate,
                          suffix: const Icon(Icons.calendar_month_rounded),
                        ),
                        const SizedBox(height: 5),
                        SizedBox(
                          width: 110,
                          height: 42,
                          child: FilledButton(
                            onPressed: saving ? null : saveAppointment,
                            style: FilledButton.styleFrom(
                              backgroundColor: blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Add',
                                    style: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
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
