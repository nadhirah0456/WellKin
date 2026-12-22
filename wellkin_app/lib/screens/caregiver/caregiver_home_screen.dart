import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../login_screen.dart';
import 'caregiver_disease_screen.dart';
import 'caregiver_record_screen.dart';

class CaregiverHomeScreen extends StatefulWidget {
  final int caregiverId;
  final String caregiverName;

  const CaregiverHomeScreen({
    super.key,
    required this.caregiverId,
    required this.caregiverName,
  });

  @override
  State<CaregiverHomeScreen> createState() => _CaregiverHomeScreenState();
}

class _CaregiverHomeScreenState extends State<CaregiverHomeScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color darkMint = Color(0xFF49C8C1);
  static const Color pageBackground = Color(0xFFFDFDFD);

  bool loading = true;
  String? errorMessage;

  List<Map<String, dynamic>> medications = [];
  List<Map<String, dynamic>> appointments = [];

  @override
  void initState() {
    super.initState();
    loadActivities();
  }

  List<Map<String, dynamic>> asMapList(dynamic value) {
    if (value is! List) return [];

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
    final dynamic rawValue = item['is_completed'];

    if (rawValue is bool) return rawValue;

    final String value = rawValue?.toString().trim().toLowerCase() ?? '';

    return value == '1' ||
        value == 'true' ||
        value == 'yes' ||
        value == 'completed';
  }

  String formatTime(String rawTime) {
    final List<String> parts = rawTime.split(':');

    if (parts.length < 2) return rawTime;

    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return rawTime;

    final String period = hour >= 12 ? 'pm' : 'am';
    final int hour12 = hour == 0
        ? 12
        : hour > 12
        ? hour - 12
        : hour;

    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  String todayName() {
    const List<String> days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[DateTime.now().weekday - 1];
  }

  Future<void> loadActivities() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final Uri url =
          Uri.parse(
            'http://10.0.2.2/wellkin_api/get_caregiver_activities.php',
          ).replace(
            queryParameters: {'caregiver_id': widget.caregiverId.toString()},
          );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to load activities.'
              : 'Invalid server response.',
        );
      }

      if (!mounted) return;

      setState(() {
        medications = asMapList(decoded['medications']);
        appointments = asMapList(decoded['appointments']);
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

  Future<void> updateTask({
    required Map<String, dynamic> task,
    required bool newValue,
  }) async {
    final String taskType = itemValue(task, 'task_type', fallback: '');

    final int taskId =
        int.tryParse(itemValue(task, 'task_id', fallback: '0')) ?? 0;

    if (taskType.isEmpty || taskId <= 0) return;

    final bool previousValue = isCompleted(task);

    setState(() {
      task['is_completed'] = newValue;
    });

    try {
      final http.Response response = await http.post(
        Uri.parse(
          'http://10.0.2.2/wellkin_api/'
          'update_caregiver_activity.php',
        ),
        body: {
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
      if (!mounted) return;

      setState(() {
        task['is_completed'] = previousValue;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 70,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Align(
                  alignment: Alignment.center,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 50),
                    child: Align(
                      alignment: Alignment.center,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 55),
                        child: Text(
                          'Family\nActivities',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 31,
                            height: 0.92,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  right: 6,
                  top: 6,
                  child: IconButton(
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 32,
                      color: Colors.black,
                    ),
                    onPressed: () async {
                      final bool? logout = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Log Out"),
                          content: const Text(
                            "Are you sure you want to log out?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text(
                                "Log Out",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (logout == true && mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 11),

          Container(width: double.infinity, height: 2.3, color: Colors.black),
        ],
      ),
    );
  }

  Widget activityCard({
    required Map<String, dynamic> task,
    required String time,
    required String iconPath,
    required String title,
    required String activity,
    required String details,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(2, 9, 9, 9),
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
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
                  if (value == null) return;

                  updateTask(task: task, newValue: value);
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
                children: [
                  SizedBox(
                    width: 88,
                    child: Column(
                      children: [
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
                          width: 46,
                          height: 46,
                          child: Image.asset(iconPath),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                          activity,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          details,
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

  Widget buildContent() {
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
        onRefresh: loadActivities,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(17, 12, 17, 25),
          children: [
            const Text(
              'Today,',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              todayName(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Medication',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (medications.isEmpty)
              const Text('No medication assigned for today.')
            else
              ...medications.map(
                (task) => activityCard(
                  task: task,
                  time: itemValue(task, 'medication_time', fallback: ''),
                  iconPath: 'assets/pillsIcon.png',
                  title: itemValue(task, 'patient_name'),
                  activity: itemValue(task, 'medication_name'),
                  details:
                      '${itemValue(task, 'per_intake')} • '
                      '${itemValue(task, 'meal_time')}',
                ),
              ),
            const SizedBox(height: 17),
            const Text(
              'Appointment',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            if (appointments.isEmpty)
              const Text('No appointment assigned for today.')
            else
              ...appointments.map(
                (task) => activityCard(
                  task: task,
                  time: itemValue(task, 'appointment_time', fallback: ''),
                  iconPath: 'assets/takeNoteIcon.png',
                  title: itemValue(task, 'patient_name'),
                  activity: itemValue(task, 'appointment_type'),
                  details:
                      '${itemValue(task, 'hospital')} • '
                      '${itemValue(task, 'person_in_charge')}',
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget navItem({
    required String iconPath,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 69,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 39,
                height: 39,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selected ? mint : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(iconPath),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 9,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 69,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: 0.18)),
          ),
        ),
        child: Row(
          children: [
            navItem(
              iconPath: 'assets/homeIcon.png',
              label: 'Home',
              selected: true,
              onTap: loadActivities,
            ),
            navItem(
              iconPath: 'assets/diseaseIcon.png',
              label: 'Disease',
              selected: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaregiverDiseaseScreen(
                      caregiverId: widget.caregiverId,
                      caregiverName: widget.caregiverName,
                    ),
                  ),
                );
              },
            ),
            navItem(
              iconPath: 'assets/personIcon.png',
              label: 'Record',
              selected: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaregiverRecordScreen(
                      caregiverId: widget.caregiverId,
                      caregiverName: widget.caregiverName,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(children: [buildHeader(), buildContent()]),
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}
