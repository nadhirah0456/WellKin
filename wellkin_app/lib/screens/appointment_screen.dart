import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class AppointmentScreen extends StatefulWidget {
  final int familyRecordsId;
  final String diseaseName;

  const AppointmentScreen({
    super.key,
    required this.familyRecordsId,
    required this.diseaseName,
  });

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  static const Color mint = Color(0xFFC8EEEA);

  final TextEditingController appointmentTypeController =
      TextEditingController();
  final TextEditingController hospitalController = TextEditingController();
  final TextEditingController personController = TextEditingController();

  TimeOfDay? selectedTime;
  DateTime? selectedDate;
  bool saving = false;

  @override
  void dispose() {
    appointmentTypeController.dispose();
    hospitalController.dispose();
    personController.dispose();
    super.dispose();
  }

  InputDecoration decoration() {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: mint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFF49C8C1)),
      ),
    );
  }

  String dateForDatabase() {
    final DateTime date = selectedDate!;
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String timeForDatabase() {
    final TimeOfDay time = selectedTime!;
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:00';
  }

  Future<void> pickTime() async {
    final TimeOfDay? result = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (result != null) {
      setState(() => selectedTime = result);
    }
  }

  Future<void> pickDate() async {
    final DateTime now = DateTime.now();

    final DateTime? result = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (result != null) {
      setState(() => selectedDate = result);
    }
  }

  Future<void> saveAppointment() async {
    if (appointmentTypeController.text.trim().isEmpty ||
        hospitalController.text.trim().isEmpty ||
        personController.text.trim().isEmpty ||
        selectedTime == null ||
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final http.Response response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/add_appointments.php'),
        headers: <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(<String, dynamic>{
          'family_records_id': widget.familyRecordsId,
          'disease_name': widget.diseaseName,
          'appointment_type': appointmentTypeController.text.trim(),
          'hospital': hospitalController.text.trim(),
          'person_in_charge': personController.text.trim(),
          'appointment_time': timeForDatabase(),
          'appointment_date': dateForDatabase(),
        }),
      );

      final dynamic decoded = jsonDecode(response.body);

      if (decoded['success'] == true) {
        if (!mounted) return;
        Navigator.pop(context, true);
      } else {
        throw Exception(
          decoded['message'] ??
              decoded['error'] ??
              'Unable to save appointment.',
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $error')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget inputField(TextEditingController controller) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 15,
        color: Colors.black,
      ),
      decoration: decoration(),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 9, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text(
                  'Appointment',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 2,
                  child: IconButton(
                    tooltip: 'Back',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 22,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(width: double.infinity, height: 2, color: Colors.black),
        ],
      ),
    );
  }

  Widget selectionBox({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15,
                  color: Colors.black,
                ),
              ),
            ),
            Icon(icon, size: 19),
          ],
        ),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label('Appointment Type'),
                    inputField(appointmentTypeController),
                    const SizedBox(height: 14),
                    label('Hospital'),
                    inputField(hospitalController),
                    const SizedBox(height: 14),
                    label('Person in charge'),
                    inputField(personController),
                    const SizedBox(height: 14),
                    label('Time'),
                    selectionBox(
                      text: selectedTime == null
                          ? 'Select time'
                          : selectedTime!.format(context),
                      icon: Icons.alarm_rounded,
                      onTap: pickTime,
                    ),
                    const SizedBox(height: 14),
                    label('Date'),
                    selectionBox(
                      text: selectedDate == null
                          ? 'Select date'
                          : '${selectedDate!.day.toString().padLeft(2, '0')}/'
                                '${selectedDate!.month.toString().padLeft(2, '0')}/'
                                '${selectedDate!.year}',
                      icon: Icons.calendar_month_rounded,
                      onTap: pickDate,
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: SizedBox(
                        width: 115,
                        height: 42,
                        child: FilledButton(
                          onPressed: saving ? null : saveAppointment,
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
                                  'Save',
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
