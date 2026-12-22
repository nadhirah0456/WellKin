import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CaregiverAppointmentScreen extends StatefulWidget {
  final int familyRecordsId;
  final String diseaseName;

  const CaregiverAppointmentScreen({
    super.key,
    required this.familyRecordsId,
    required this.diseaseName,
  });

  @override
  State<CaregiverAppointmentScreen> createState() =>
      _CaregiverAppointmentScreenState();
}

class _CaregiverAppointmentScreenState
    extends State<CaregiverAppointmentScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color blue = Color(0xFF3049F4);

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController appointmentTypeController =
      TextEditingController();

  final TextEditingController hospitalController = TextEditingController();

  final TextEditingController personInChargeController =
      TextEditingController();

  TimeOfDay? selectedTime;
  DateTime? selectedDate;

  bool saving = false;

  @override
  void dispose() {
    appointmentTypeController.dispose();
    hospitalController.dispose();
    personInChargeController.dispose();
    super.dispose();
  }

  String displayTime(TimeOfDay? time) {
    if (time == null) {
      return 'Select time';
    }

    final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;

    final String minute = time.minute.toString().padLeft(2, '0');

    final String period = time.period == DayPeriod.am ? 'am' : 'pm';

    return '$hour:$minute $period';
  }

  String databaseTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:00';
  }

  String displayDate(DateTime? date) {
    if (date == null) {
      return 'Select date';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String databaseDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> selectTime() async {
    final TimeOfDay? result = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (result == null) {
      return;
    }

    setState(() {
      selectedTime = result;
    });
  }

  Future<void> selectDate() async {
    final DateTime now = DateTime.now();

    final DateTime? result = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (result == null) {
      return;
    }

    setState(() {
      selectedDate = result;
    });
  }

  InputDecoration inputDecoration() {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: mint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: blue, width: 1.2),
      ),
    );
  }

  String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label.';
    }

    return null;
  }

  Widget textField({
    required String label,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            decoration: inputDecoration(),
            validator: (String? value) => requiredField(value, label),
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 14, 16, 0),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Positioned(
                  left: 0,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                  ),
                ),
                const Text(
                  'Appointment',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(width: double.infinity, height: 2, color: Colors.black),
        ],
      ),
    );
  }

  Future<void> saveAppointment() async {
    FocusScope.of(context).unfocus();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select appointment time.'),
          backgroundColor: Colors.redAccent,
        ),
      );

      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select appointment date.'),
          backgroundColor: Colors.redAccent,
        ),
      );

      return;
    }

    setState(() {
      saving = true;
    });

    try {
      final http.Response response = await http
          .post(
            Uri.parse('http://10.0.2.2/wellkin_api/save_appointment.php'),
            body: <String, String>{
              'family_records_id': widget.familyRecordsId.toString(),
              'disease_name': widget.diseaseName,
              'appointment_type': appointmentTypeController.text.trim(),
              'hospital': hospitalController.text.trim(),
              'person_in_charge': personInChargeController.text.trim(),
              'appointment_time': databaseTime(selectedTime!),
              'appointment_date': databaseDate(selectedDate!),
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.body.trim().isEmpty) {
        throw Exception('save_appointment.php returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to save appointment.'
              : 'Invalid server response.',
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment saved successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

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

  Widget selectionBox({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: mint,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Icon(icon, size: 18),
                ],
              ),
            ),
          ),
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
          children: <Widget>[
            header(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 25, 24, 30),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: <Widget>[
                      textField(
                        label: 'Appointment Type',
                        controller: appointmentTypeController,
                      ),
                      textField(
                        label: 'Hospital',
                        controller: hospitalController,
                      ),
                      textField(
                        label: 'Person in charge',
                        controller: personInChargeController,
                      ),
                      selectionBox(
                        label: 'Time',
                        value: displayTime(selectedTime),
                        icon: Icons.access_time_rounded,
                        onTap: selectTime,
                      ),
                      selectionBox(
                        label: 'Date',
                        value: displayDate(selectedDate),
                        icon: Icons.calendar_month_rounded,
                        onTap: selectDate,
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 112,
                        height: 42,
                        child: FilledButton(
                          onPressed: saving ? null : saveAppointment,
                          style: FilledButton.styleFrom(backgroundColor: blue),
                          child: saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Submit'),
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
