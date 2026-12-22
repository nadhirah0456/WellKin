import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MedicationScreen extends StatefulWidget {
  final int familyRecordsId;
  final String diseaseName;

  const MedicationScreen({
    super.key,
    required this.familyRecordsId,
    required this.diseaseName,
  });

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  static const Color mint = Color(0xFFC8EEEA);

  final TextEditingController medicationController = TextEditingController();

  String selectedIntake = '1 Tablet';

  String selectedMeal = 'After Meal';

  String selectedRepeat = 'Everyday';

  TimeOfDay? selectedTime;

  bool saving = false;

  @override
  void dispose() {
    medicationController.dispose();
    super.dispose();
  }

  InputDecoration decoration() {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: mint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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

  String databaseTime() {
    final TimeOfDay time = selectedTime!;

    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:00';
  }

  Future<void> chooseTime() async {
    final TimeOfDay? result = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (result != null) {
      setState(() {
        selectedTime = result;
      });
    }
  }

  Future<void> saveMedication() async {
    if (medicationController.text.trim().isEmpty || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );

      return;
    }

    setState(() {
      saving = true;
    });

    try {
      final http.Response response = await http.post(
        Uri.parse(
          'http://10.0.2.2/'
          'wellkin_api/'
          'add_medication.php',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'family_records_id': widget.familyRecordsId,
          'disease_name': widget.diseaseName,
          'medication_name': medicationController.text.trim(),
          'per_intake': selectedIntake,
          'meal_time': selectedMeal,
          'medication_time': databaseTime(),
          'repeat_type': selectedRepeat,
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
              'Unable to save medication.',
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $error')));
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  Widget label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 14,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(7, 9, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text(
                  'Medication',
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
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 22,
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
                    label('Meds Type'),
                    TextField(
                      controller: medicationController,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 15,
                        color: Colors.black,
                      ),
                      decoration: decoration(),
                    ),
                    const SizedBox(height: 12),
                    label('Per Intake'),
                    DropdownButtonFormField<String>(
                      initialValue: selectedIntake,
                      decoration: decoration(),
                      items:
                          const [
                                '1/2 Tablet',
                                '1 Tablet',
                                '2 Tablet',
                                '3 Tablet',
                                '4 Tablet',
                              ]
                              .map(
                                (String item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 15,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            selectedIntake = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    label('Before/After meals'),
                    DropdownButtonFormField<String>(
                      initialValue: selectedMeal,
                      decoration: decoration(),
                      items:
                          const [
                                'Before Meal',
                                'After Meal',
                                'Before/After Meal',
                              ]
                              .map(
                                (String item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 15,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            selectedMeal = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    label('Time'),
                    InkWell(
                      onTap: chooseTime,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: mint,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                selectedTime == null
                                    ? 'Select time'
                                    : selectedTime!.format(context),
                              ),
                            ),
                            const Icon(Icons.alarm_rounded, size: 17),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    label('Repeat'),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRepeat,
                      decoration: decoration(),
                      items:
                          const [
                                'Everyday',
                                'Monday',
                                'Tuesday',
                                'Wednesday',
                                'Thursday',
                                'Friday',
                                'Saturday',
                                'Sunday',
                              ]
                              .map(
                                (String item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 15,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            selectedRepeat = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: SizedBox(
                        width: 110,
                        height: 39,
                        child: FilledButton(
                          onPressed: saving ? null : saveMedication,
                          child: saving
                              ? const SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Save'),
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
