import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'disease_screen.dart';
import 'given_access_screen.dart';
import 'login_screen.dart';
import 'record_details_screen.dart';
import 'record_screen.dart';

class HomeScreen extends StatefulWidget {
  final int userId;

  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color mint = Color(0xFFC8EEEA);

  static const Color darkMint = Color(0xFF49C8C1);

  bool loading = true;
  String? errorMessage;

  List<Map<String, dynamic>> medications = [];

  List<Map<String, dynamic>> appointments = [];

  int firstFamilyRecordsId = 0;

  @override
  void initState() {
    super.initState();
    loadFamilyActivities();
  }

  List<Map<String, dynamic>> toMapList(dynamic value) {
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

    return value == '1' || value == 'true' || value == 'completed';
  }

  String formatTime(String rawTime) {
    if (rawTime.trim().isEmpty) {
      return '--:--';
    }

    final List<String> parts = rawTime.split(':');

    if (parts.length < 2) {
      return rawTime;
    }

    final int? hour = int.tryParse(parts[0]);

    final int? minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) {
      return rawTime;
    }

    final String period = hour >= 12 ? 'pm' : 'am';

    final int displayHour = hour == 0
        ? 12
        : hour > 12
        ? hour - 12
        : hour;

    return '$displayHour:'
        '${minute.toString().padLeft(2, '0')} '
        '$period';
  }

  String currentDay() {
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

  Future<void> loadFamilyActivities() async {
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
            'http://10.0.2.2/'
            'wellkin_api/'
            'get_family_activities.php',
          ).replace(
            queryParameters: <String, String>{
              'user_id': widget.userId.toString(),
            },
          );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      debugPrint(
        'User activities: '
        '${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned '
          '${response.statusCode}.',
        );
      }

      final String responseBody = response.body.trim();

      if (responseBody.isEmpty) {
        throw Exception(
          'get_family_activities.php '
          'returned an empty response.',
        );
      }

      if (responseBody.startsWith('<')) {
        throw Exception(
          'get_family_activities.php '
          'returned HTML instead of JSON.',
        );
      }

      final dynamic decoded = jsonDecode(responseBody);

      if (decoded is! Map<String, dynamic>) {
        throw Exception(
          'Invalid response from '
          'get_family_activities.php.',
        );
      }

      if (decoded['success'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load activities.',
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        /*
         * Your existing PHP key is singular:
         * "medication"
         */
        medications = toMapList(decoded['medication']);

        appointments = toMapList(decoded['appointments']);

        firstFamilyRecordsId =
            int.tryParse(
              decoded['first_family_records_id']?.toString() ?? '0',
            ) ??
            0;

        loading = false;
      });
    } on FormatException {
      if (!mounted) {
        return;
      }

      setState(() {
        loading = false;
        errorMessage =
            'The PHP file returned '
            'invalid JSON.';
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

  Future<void> logout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Log Out',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Are you sure you want '
            'to log out?',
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

    if (confirmed != true || !mounted) {
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        children: [
          SizedBox(
            height: 66,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 55),
                  child: Text(
                    'Family\nActivities',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 31,
                      height: 0.90,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),
                Positioned(
                  right: -8,
                  top: 7,
                  child: IconButton(
                    tooltip: 'Log Out',
                    onPressed: logout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 25,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            height: 2.3,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget statusIcon(bool completed) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: completed ? Colors.green : Colors.redAccent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        completed ? Icons.check_rounded : Icons.close_rounded,
        color: Colors.white,
        size: 16,
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget activityCard({
    required Map<String, dynamic> item,
    required bool medication,
  }) {
    final String time = formatTime(
      itemValue(
        item,
        medication ? 'medication_time' : 'appointment_time',
        fallback: '',
      ),
    );

    final String parentLabel = itemValue(
      item,
      'relationship',
      fallback: itemValue(item, 'parent_name', fallback: 'Parent'),
    );

    final String activityName = itemValue(
      item,
      medication ? 'medication_name' : 'appointment_type',
    );

    final String middleText = itemValue(
      item,
      medication ? 'per_intake' : 'hospital',
    );

    final String bottomText = itemValue(
      item,
      medication ? 'meal_time' : 'person_in_charge',
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(7, 7, 8, 7),
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          statusIcon(isCompleted(item)),
          const SizedBox(width: 7),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 66,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: mint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            time,
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Image.asset(
                          medication
                              ? 'assets/pillsIcon.png'
                              : 'assets/takeNoteIcon.png',
                          width: 28,
                          height: 28,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          parentLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          activityName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          middleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 8,
                          ),
                        ),
                        Text(
                          bottomText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 8,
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

  Widget emptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(16),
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

  Widget buildContent() {
    if (loading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator(color: darkMint)),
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
                const SizedBox(height: 14),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: loadFamilyActivities,
                  icon: const Icon(Icons.refresh_rounded),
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
        color: darkMint,
        onRefresh: loadFamilyActivities,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(21, 10, 21, 24),
          children: [
            const Text(
              'Today,',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              currentDay(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 13),
            buildSectionTitle('Medication'),
            if (medications.isEmpty)
              emptyCard(
                'No medication '
                'scheduled for today.',
              )
            else
              ...medications.map(
                (Map<String, dynamic> item) =>
                    activityCard(item: item, medication: true),
              ),
            const SizedBox(height: 11),
            buildSectionTitle('Appointment'),
            if (appointments.isEmpty)
              emptyCard(
                'No appointment '
                'scheduled for today.',
              )
            else
              ...appointments.map(
                (Map<String, dynamic> item) =>
                    activityCard(item: item, medication: false),
              ),
          ],
        ),
      ),
    );
  }

  Widget navigationButton({
    required String imagePath,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 66,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: active ? mint : Colors.transparent,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Image.asset(imagePath, fit: BoxFit.contain),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 8,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: 0.20)),
          ),
        ),
        child: Row(
          children: [
            navigationButton(
              imagePath: 'assets/homeIcon.png',
              label: 'Home',
              active: true,
              onTap: loadFamilyActivities,
            ),
            navigationButton(
              imagePath: 'assets/personIcon.png',
              label: 'Record',
              active: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecordScreen(userId: widget.userId),
                  ),
                );
              },
            ),
            navigationButton(
              imagePath: 'assets/diseaseIcon.png',
              label: 'Disease',
              active: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DiseaseScreen(userId: widget.userId),
                  ),
                );
              },
            ),
            navigationButton(
              imagePath: 'assets/accessIcon.png',
              label: 'Access',
              active: false,
              onTap: () {
                if (firstFamilyRecordsId <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No family record '
                        'is available.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GivenAccessScreen(
                      userId: widget.userId,
                      familyRecordsId: firstFamilyRecordsId,
                    ),
                  ),
                );
              },
            ),
            navigationButton(
              imagePath: 'assets/manageIcon.png',
              label: 'Manage',
              active: false,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Manage is not '
                      'available for '
                      'family users.',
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
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        bottom: false,
        child: Column(children: [buildHeader(), buildContent()]),
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}
