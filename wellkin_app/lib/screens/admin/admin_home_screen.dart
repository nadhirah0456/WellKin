import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../login_screen.dart';
import 'record_screen.dart';
import 'disease_management_screen.dart';
import 'caregiver_details_screen.dart';
import 'caregiver_management_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  static const Color mintColor = Color(0xFFC8EEEA);

  static const Color darkMintColor = Color(0xFF49C8C1);

  List<Map<String, dynamic>> medications = [];
  List<Map<String, dynamic>> appointments = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    fetchFamilyActivities();
  }

  Future<void> fetchFamilyActivities() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      Uri.parse('http://10.0.2.2/wellkin_api/get_family_activities.php');

      final Uri url = Uri.parse(
        'http://10.0.2.2/wellkin_api/get_family_activities.php',
      );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      debugPrint('Activities response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server returned ${response.statusCode}');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response from PHP.');
      }

      if (decoded['success'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load activities.',
        );
      }

      final List<Map<String, dynamic>> medicationList = convertToMapList(
        decoded['medication'],
      );

      final List<Map<String, dynamic>> appointmentList = convertToMapList(
        decoded['appointments'],
      );

      if (!mounted) return;

      setState(() {
        medications = medicationList;
        appointments = appointmentList;
        isLoading = false;
      });
    } catch (error) {
      debugPrint('Fetch family activities error: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;

        errorMessage =
            'Cannot load family activities.\n\n'
            'Please check:\n'
            '• WAMP is green\n'
            '• get_family_activities.php exists\n'
            '• ApiConfig.baseUrl is correct\n\n'
            '$error';
      });
    }
  }

  List<Map<String, dynamic>> convertToMapList(dynamic value) {
    if (value is! List) {
      return [];
    }

    return value
        .whereType<Map>()
        .map(
          (Map item) => item.map((dynamic key, dynamic value) {
            return MapEntry(key.toString(), value);
          }),
        )
        .toList();
  }

  String getValue(
    Map<String, dynamic> item,
    String key, {
    String fallback = '-',
  }) {
    final String value = item[key]?.toString().trim() ?? '';

    if (value.isEmpty) {
      return fallback;
    }

    return value;
  }

  int getId(Map<String, dynamic> item, String key) {
    return int.tryParse(item[key]?.toString() ?? '') ?? -1;
  }

  bool isTaskCompleted(Map<String, dynamic> item) {
    final dynamic rawCompleted = item['is_completed'];

    if (rawCompleted is bool) {
      return rawCompleted;
    }

    final String completedText =
        rawCompleted?.toString().trim().toLowerCase() ?? '';

    final String caregiverStatus =
        item['caregiver_status']?.toString().trim().toLowerCase() ?? '';

    return completedText == '1' ||
        completedText == 'true' ||
        completedText == 'yes' ||
        completedText == 'completed' ||
        caregiverStatus == 'completed';
  }

  Widget buildTrackingIcon(bool completed) {
    return Container(
      width: 27,
      height: 27,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: completed ? Colors.green : Colors.redAccent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        completed ? Icons.check_rounded : Icons.close_rounded,
        color: Colors.white,
        size: 18,
      ),
    );
  }

  String formatTime(String time) {
    if (time.trim().isEmpty) {
      return '--:--';
    }

    final List<String> parts = time.split(':');

    if (parts.length < 2) {
      return time;
    }

    final int? hour = int.tryParse(parts[0]);

    final int? minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) {
      return time;
    }

    final String period = hour >= 12 ? 'pm' : 'am';

    final int hour12;

    if (hour == 0) {
      hour12 = 12;
    } else if (hour > 12) {
      hour12 = hour - 12;
    } else {
      hour12 = hour;
    }

    return '$hour12:'
        '${minute.toString().padLeft(2, '0')} '
        '$period';
  }

  String getCurrentDay() {
    const List<String> days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];

    return days[DateTime.now().weekday - 1];
  }

  Future<void> logout() async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Log Out',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out?',
            style: TextStyle(fontFamily: 'Fredoka'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (result != true || !mounted) {
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Center(
                child: Text(
                  'Family\nActivities',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 31,
                    height: 0.92,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),

              Positioned(
                right: 0,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No new notifications.'),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 25,
                        color: Colors.black,
                      ),
                    ),

                    IconButton(
                      tooltip: 'Log Out',
                      onPressed: logout,
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 25,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // More space between title and line
          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            height: 2.5,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 19,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget buildMedicationCard(Map<String, dynamic> medication) {
    final bool completed = isTaskCompleted(medication);

    final String parentName = getValue(medication, 'parent_name');

    final String diseaseName = getValue(medication, 'disease_name');

    final String medicationTime = formatTime(
      getValue(medication, 'medication_time', fallback: ''),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.fromLTRB(10, 11, 12, 11),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          buildTrackingIcon(completed),

          const SizedBox(width: 9),

          // LEFT SECTION
          SizedBox(
            width: 112,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // White time box
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    medicationTime,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  parentName,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  diseaseName,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 1,
            height: 70,
            margin: const EdgeInsets.symmetric(horizontal: 11),
            color: Colors.black26,
          ),

          // RIGHT SECTION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getValue(medication, 'medication_name'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  getValue(medication, 'per_intake'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  getValue(medication, 'meal_time'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAppointmentCard(Map<String, dynamic> appointment) {
    final bool completed = isTaskCompleted(appointment);

    final String parentName = getValue(appointment, 'parent_name');

    final String diseaseName = getValue(appointment, 'disease_name');

    final String appointmentTime = formatTime(
      getValue(appointment, 'appointment_time', fallback: ''),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.fromLTRB(10, 11, 12, 11),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          buildTrackingIcon(completed),

          const SizedBox(width: 9),

          // LEFT SECTION
          SizedBox(
            width: 112,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // White time box
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    appointmentTime,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  parentName,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  diseaseName,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 1,
            height: 70,
            margin: const EdgeInsets.symmetric(horizontal: 11),
            color: Colors.black26,
          ),

          // RIGHT SECTION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getValue(appointment, 'appointment_type'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  getValue(appointment, 'hospital'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  getValue(appointment, 'person_in_charge'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 12,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget buildMainContent() {
    if (isLoading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator(color: darkMintColor)),
      );
    }

    if (errorMessage != null) {
      return Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 15),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: fetchFamilyActivities,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: RefreshIndicator(
        color: darkMintColor,
        onRefresh: fetchFamilyActivities,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
          children: [
            Column(
              children: [
                const Text(
                  "Today",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 28, // Smaller than page title (31)
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  getCurrentDay(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            buildSectionTitle('Medication'),
            if (medications.isEmpty)
              buildEmptyCard('No medication scheduled for today.')
            else
              ...medications.map(buildMedicationCard),
            const SizedBox(height: 14),
            buildSectionTitle('Appointment'),
            if (appointments.isEmpty)
              buildEmptyCard('No appointment scheduled for today.')
            else
              ...appointments.map(buildAppointmentCard),
          ],
        ),
      ),
    );
  }

  Widget navButton({
    required BuildContext context,
    required String imagePath,
    required String label,
    required Widget destination,
    required bool isActive,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (isActive) {
              return;
            }

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => destination),
            );
          },
          child: SizedBox(
            height: 70,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: label == 'Caregiver' || label == 'Manage' ? 42 : 36,

                  height: label == 'Caregiver' || label == 'Manage' ? 42 : 36,

                  padding: EdgeInsets.all(
                    label == 'Caregiver' || label == 'Manage' ? 4 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? mintColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          debugPrint(
                            'Cannot load asset: '
                            '$imagePath\n$error',
                          );

                          return const Icon(
                            Icons.image_not_supported_outlined,
                            size: 21,
                            color: Colors.black,
                          );
                        },
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 9,
                    height: 1,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildAdminBottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.black.withValues(alpha: 0.20),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              offset: const Offset(0, -2),
              blurRadius: 5,
            ),
          ],
        ),
        child: Row(
          children: [
            navButton(
              context: context,
              imagePath: 'assets/homeIcon.png',
              label: 'Home',
              destination: const AdminHomeScreen(),
              isActive: true,
            ),

            navButton(
              context: context,
              imagePath: 'assets/personIcon.png',
              label: 'Record',
              destination: const AdminRecordScreen(),
              isActive: false,
            ),

            navButton(
              context: context,
              imagePath: 'assets/diseaseIcon.png',
              label: 'Disease',
              destination: const DiseaseManagementScreen(),
              isActive: false,
            ),

            navButton(
              context: context,
              imagePath: 'assets/caregiverIcon.png',
              label: 'Caregiver',
              destination: const CaregiverDetailsScreen(),
              isActive: false,
            ),

            navButton(
              context: context,
              imagePath: 'assets/manageIcon.png',
              label: 'Manage',
              destination: const CaregiverManagementScreen(),
              isActive: false,
            ),

            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Admin Access page is not ready yet.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: SizedBox(
                    height: 70,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Image.asset(
                            'assets/accessIcon.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                            errorBuilder:
                                (
                                  BuildContext context,
                                  Object error,
                                  StackTrace? stackTrace,
                                ) {
                                  return const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 21,
                                    color: Colors.black,
                                  );
                                },
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Access',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 9,
                            color: Colors.black,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        bottom: false,
        child: Column(children: [buildHeader(), buildMainContent()]),
      ),
      bottomNavigationBar: buildAdminBottomNavigation(),
    );
  }
}
