import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'caregiver_appointment_screen.dart';
import 'caregiver_medication_screen.dart';

class CaregiverDiseaseDetailScreen extends StatefulWidget {
  final int caregiverId;
  final String caregiverName;
  final int familyRecordsId;
  final String patientName;
  final String diseaseName;

  const CaregiverDiseaseDetailScreen({
    super.key,
    required this.caregiverId,
    required this.caregiverName,
    required this.familyRecordsId,
    required this.patientName,
    required this.diseaseName,
  });

  @override
  State<CaregiverDiseaseDetailScreen> createState() =>
      _CaregiverDiseaseDetailScreenState();
}

class _CaregiverDiseaseDetailScreenState
    extends State<CaregiverDiseaseDetailScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color darkMint = Color(0xFF49C8C1);

  bool loading = true;
  String? errorMessage;

  List<Map<String, dynamic>> medications = [];
  List<Map<String, dynamic>> appointments = [];

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  List<Map<String, dynamic>> asMapList(dynamic value) {
    if (value is! List) {
      return [];
    }

    return value
        .whereType<Map>()
        .map(
          (Map item) => item.map(
            (dynamic key, dynamic value) => MapEntry(key.toString(), value),
          ),
        )
        .toList();
  }

  String itemValue(
    Map<String, dynamic> item,
    String key, {
    String fallback = '-',
  }) {
    final String result = item[key]?.toString().trim() ?? '';

    return result.isEmpty ? fallback : result;
  }

  bool isCompleted(Map<String, dynamic> item) {
    final dynamic raw = item['is_completed'];

    if (raw is bool) {
      return raw;
    }

    final String value = raw?.toString().trim().toLowerCase() ?? '';

    final String status = itemValue(
      item,
      'caregiver_status',
      fallback: '',
    ).toLowerCase();

    return value == '1' || value == 'true' || status == 'completed';
  }

  String formatTime(String rawTime) {
    final List<String> parts = rawTime.split(':');

    if (parts.length < 2) {
      return rawTime;
    }

    final int? hour = int.tryParse(parts[0]);

    final int? minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) {
      return rawTime;
    }

    final int hour12 = hour == 0
        ? 12
        : hour > 12
        ? hour - 12
        : hour;

    final String period = hour >= 12 ? 'pm' : 'am';

    return '$hour12:'
        '${minute.toString().padLeft(2, '0')} '
        '$period';
  }

  Future<void> loadDetails() async {
    if (!mounted) {
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final Uri url =
          Uri.parse(
            'http://10.0.2.2/wellkin_api/'
            'get_disease_details.php',
          ).replace(
            queryParameters: <String, String>{
              'family_records_id': widget.familyRecordsId.toString(),
              'disease_name': widget.diseaseName,
            },
          );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      if (response.body.trim().isEmpty) {
        throw Exception('get_disease_details.php returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ??
                    'Unable to load disease details.'
              : 'Invalid server response.',
        );
      }

      if (!mounted) {
        return;
      }

      final List<Map<String, dynamic>> loadedMedications = asMapList(
        decoded['medications'],
      );

      final List<Map<String, dynamic>> loadedAppointments = asMapList(
        decoded['appointments'],
      );

      setState(() {
        medications = loadedMedications
            .where((Map<String, dynamic> item) => !isCompleted(item))
            .toList();

        appointments = loadedAppointments
            .where((Map<String, dynamic> item) => !isCompleted(item))
            .toList();

        loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        loading = false;
        errorMessage = error.toString();
      });
    }
  }

  Future<void> updateTask({
    required Map<String, dynamic> task,
    required bool newValue,
    required String taskType,
    required String idKey,
  }) async {
    final int taskId = int.tryParse(itemValue(task, idKey, fallback: '0')) ?? 0;

    if (taskId <= 0) {
      return;
    }

    final bool previousValue = isCompleted(task);

    setState(() {
      task['is_completed'] = newValue;
      task['caregiver_status'] = newValue ? 'Completed' : 'Pending';
    });

    try {
      final http.Response response = await http.post(
        Uri.parse(
          'http://10.0.2.2/wellkin_api/'
          'update_caregiver_activity.php',
        ),
        body: <String, String>{
          'caregiver_id': widget.caregiverId.toString(),
          'task_type': taskType,
          'task_id': taskId.toString(),
          'is_completed': newValue ? '1' : '0',
        },
      );

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to update activity.'
              : 'Invalid update response.',
        );
      }

      if (!mounted) return;

      if (newValue) {
        setState(() {
          if (taskType == 'medication') {
            medications.remove(task);
          } else if (taskType == 'appointment') {
            appointments.remove(task);
          }
        });
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        task['is_completed'] = previousValue;
        task['caregiver_status'] = previousValue ? 'Completed' : 'Pending';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> openAddMedication() async {
    final bool? saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CaregiverMedicationScreen(
          familyRecordsId: widget.familyRecordsId,
          diseaseName: widget.diseaseName,
        ),
      ),
    );

    if (saved == true) {
      await loadDetails();
    }
  }

  Future<void> openAddAppointment() async {
    final bool? saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CaregiverAppointmentScreen(
          familyRecordsId: widget.familyRecordsId,
          diseaseName: widget.diseaseName,
        ),
      ),
    );

    if (saved == true) {
      await loadDetails();
    }
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 14, 16, 0),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Center(
                  child: Text(
                    widget.diseaseName,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 28,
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
          Container(width: double.infinity, height: 2.2, color: Colors.black),
          const SizedBox(height: 12),
          Text(
            widget.patientName,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Today,',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle({required String title, required VoidCallback onAdd}) {
    return Row(
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onAdd,
          borderRadius: BorderRadius.circular(20),
          child: const CircleAvatar(
            radius: 13,
            backgroundColor: darkMint,
            child: Icon(Icons.add, size: 18, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget activityCard({
    required Map<String, dynamic> task,
    required String taskType,
    required String idKey,
    required String time,
    required String iconPath,
    required String title,
    required String secondLine,
    required String thirdLine,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(2, 9, 9, 9),
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 48,
            child: Transform.scale(
              scale: 1.20,
              child: Checkbox(
                value: isCompleted(task),
                checkColor: Colors.white,
                fillColor: MaterialStateProperty.resolveWith<Color>((
                  Set<MaterialState> states,
                ) {
                  if (states.contains(MaterialState.selected)) {
                    return darkMint;
                  }
                  return Colors.white;
                }),
                side: const BorderSide(color: darkMint, width: 1.6),
                onChanged: (bool? value) {
                  if (value == null) {
                    return;
                  }

                  updateTask(
                    task: task,
                    newValue: value,
                    taskType: taskType,
                    idKey: idKey,
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 88,
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 82,
                          height: 31,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: mint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            formatTime(time),
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: 45,
                          height: 45,
                          child: Image.asset(iconPath),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          secondLine,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          thirdLine,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget content() {
    if (loading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator(color: darkMint)),
      );
    }

    if (errorMessage != null) {
      return Expanded(
        child: Center(child: Text(errorMessage!, textAlign: TextAlign.center)),
      );
    }

    return Expanded(
      child: RefreshIndicator(
        onRefresh: loadDetails,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 25),
          children: <Widget>[
            sectionTitle(title: 'Medication', onAdd: openAddMedication),
            const SizedBox(height: 8),
            if (medications.isEmpty)
              const Text('No medication record.')
            else
              ...medications.map(
                (Map<String, dynamic> item) => activityCard(
                  task: item,
                  taskType: 'medication',
                  idKey: 'medication_id',
                  time: itemValue(item, 'medication_time', fallback: ''),
                  iconPath: 'assets/pillsIcon.png',
                  title: itemValue(item, 'medication_name'),
                  secondLine: itemValue(item, 'per_intake'),
                  thirdLine: itemValue(item, 'meal_time'),
                ),
              ),
            const SizedBox(height: 18),
            sectionTitle(title: 'Appointment', onAdd: openAddAppointment),
            const SizedBox(height: 8),
            if (appointments.isEmpty)
              const Text('No appointment record.')
            else
              ...appointments.map(
                (Map<String, dynamic> item) => activityCard(
                  task: item,
                  taskType: 'appointment',
                  idKey: 'appointment_id',
                  time: itemValue(item, 'appointment_time', fallback: ''),
                  iconPath: 'assets/takeNoteIcon.png',
                  title: itemValue(item, 'appointment_type'),
                  secondLine: itemValue(item, 'hospital'),
                  thirdLine: itemValue(item, 'person_in_charge'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(child: Column(children: <Widget>[header(), content()])),
    );
  }
}
