import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MedicationManagementScreen extends StatefulWidget {
  final int familyRecordsId;
  final String diseaseName;

  const MedicationManagementScreen({
    super.key,
    required this.familyRecordsId,
    required this.diseaseName,
  });

  @override
  State<MedicationManagementScreen> createState() =>
      _MedicationManagementScreenState();
}

class _MedicationManagementScreenState
    extends State<MedicationManagementScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color blue = Color(0xFF3049F4);

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController medicationController = TextEditingController();

  final TextEditingController perIntakeController = TextEditingController();

  final TextEditingController mealTimeController = TextEditingController();

  final TextEditingController timeController = TextEditingController();

  static const List<String> repeatOptions = <String>[
    'Everyday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String selectedRepeat = 'Everyday';
  bool saving = false;

  @override
  void dispose() {
    medicationController.dispose();
    perIntakeController.dispose();
    mealTimeController.dispose();
    timeController.dispose();
    super.dispose();
  }

  String formatSelectedTime(TimeOfDay time) {
    final int hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;

    final String minute = time.minute.toString().padLeft(2, '0');

    final String period = time.period == DayPeriod.am ? 'am' : 'pm';

    return '$hour12:$minute $period';
  }

  String convertDisplayTimeToDatabase(String displayTime) {
    final RegExp expression = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(am|pm)$',
      caseSensitive: false,
    );

    final RegExpMatch? match = expression.firstMatch(displayTime.trim());

    if (match == null) {
      return displayTime.trim();
    }

    int hour = int.parse(match.group(1)!);
    final String minute = match.group(2)!;
    final String period = match.group(3)!.toLowerCase();

    if (period == 'am' && hour == 12) {
      hour = 0;
    } else if (period == 'pm' && hour != 12) {
      hour += 12;
    }

    return '${hour.toString().padLeft(2, '0')}:$minute';
  }

  Future<void> pickTime() async {
    final TimeOfDay? result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      timeController.text = formatSelectedTime(result);
    });
  }

  Future<void> saveMedication() async {
    FocusScope.of(context).unfocus();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      saving = true;
    });

    try {
      final http.Response response = await http.post(
        Uri.parse('http://10.0.2.2/wellkin_api/save_medication.php'),
        headers: const <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(<String, dynamic>{
          'family_records_id': widget.familyRecordsId,
          'disease_name': widget.diseaseName,
          'medication_name': medicationController.text.trim(),
          'per_intake': perIntakeController.text.trim(),
          'meal_time': mealTimeController.text.trim(),
          'medication_time': convertDisplayTimeToDatabase(timeController.text),
          'repeat_type': selectedRepeat,
        }),
      );

      if (response.body.trim().isEmpty) {
        throw Exception('The PHP API returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to save medication.'
              : 'Invalid server response.',
        );
      }

      if (!mounted) {
        return;
      }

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

  InputDecoration fieldDecoration({Widget? suffixIcon}) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: mint,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFF49C8C1), width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget buildTextField(
    String label,
    TextEditingController controller, {
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            readOnly: onTap != null,
            onTap: onTap,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 13,
              color: Colors.black,
            ),
            decoration: fieldDecoration(suffixIcon: suffixIcon),
            validator: (String? value) {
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

  Widget buildRepeatDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Repeat',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          DropdownButtonFormField<String>(
            value: selectedRepeat,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.black54,
            ),
            decoration: fieldDecoration(),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 13,
              color: Colors.black,
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(16),
            items: repeatOptions.map((String day) {
              return DropdownMenuItem<String>(value: day, child: Text(day));
            }).toList(),
            onChanged: (String? value) {
              if (value == null) {
                return;
              }

              setState(() {
                selectedRepeat = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 15, 18, 0),
      child: Column(
        children: <Widget>[
          Stack(
            alignment: Alignment.center,
            children: <Widget>[
              const Center(
                child: Text(
                  'Medication',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              Positioned(
                left: 8,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.88,
              height: 2.3,
              color: Colors.black,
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
            buildHeader(),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        buildTextField('Meds Type', medicationController),
                        buildTextField('Per Intake', perIntakeController),
                        buildTextField(
                          'Before/After meals',
                          mealTimeController,
                        ),
                        buildTextField(
                          'Time',
                          timeController,
                          onTap: pickTime,
                          suffixIcon: const Icon(Icons.alarm_rounded),
                        ),
                        buildRepeatDropdown(),
                        const SizedBox(height: 5),
                        SizedBox(
                          width: 110,
                          height: 42,
                          child: FilledButton(
                            onPressed: saving ? null : saveMedication,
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
