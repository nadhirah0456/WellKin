import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../appointment_screen.dart';
import '../medication_screen.dart';

class DiseaseDetailScreen extends StatefulWidget {
  final int familyRecordsId;
  final String diseaseName;
  final String parentType;

  const DiseaseDetailScreen({
    super.key,
    required this.familyRecordsId,
    required this.diseaseName,
    required this.parentType,
  });

  @override
  State<DiseaseDetailScreen> createState() => _DiseaseDetailScreenState();
}

class _DiseaseDetailScreenState extends State<DiseaseDetailScreen> {
  static const Color mint = Color(0xFFC8EEEA);

  static const Color darkMint = Color(0xFF49C8C1);

  List<Map<String, dynamic>> medications = [];

  List<Map<String, dynamic>> appointments = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  List<Map<String, dynamic>> decodeList(String body) {
    final dynamic decoded = jsonDecode(body);

    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map(
            (Map item) => item.map(
              (dynamic key, dynamic value) => MapEntry(key.toString(), value),
            ),
          )
          .toList();
    }

    if (decoded is Map<String, dynamic>) {
      final dynamic data =
          decoded['data'] ?? decoded['medications'] ?? decoded['appointments'];

      if (data is List) {
        return data
            .whereType<Map>()
            .map(
              (Map item) => item.map(
                (dynamic key, dynamic value) => MapEntry(key.toString(), value),
              ),
            )
            .toList();
      }
    }

    return [];
  }

  String value(Map<String, dynamic> item, String key, {String fallback = '-'}) {
    final String result = item[key]?.toString().trim() ?? '';

    return result.isEmpty ? fallback : result;
  }

  bool completed(Map<String, dynamic> item) {
    final String status = value(
      item,
      'caregiver_status',
      fallback: '',
    ).toLowerCase();

    final dynamic raw = item['is_completed'];

    return status == 'completed' || raw == true || raw?.toString() == '1';
  }

  String formatTime(String rawTime) {
    try {
      final List<String> parts = rawTime.trim().split(':');

      final int hour = int.parse(parts[0]);

      final int minute = int.parse(parts[1].split(' ').first);

      final String period = hour >= 12 ? 'pm' : 'am';

      final int hour12 = hour == 0
          ? 12
          : hour > 12
          ? hour - 12
          : hour;

      return '$hour12:'
          '${minute.toString().padLeft(2, '0')} '
          '$period';
    } catch (_) {
      return rawTime;
    }
  }

  String currentDayName() {
    const List<String> days = <String>[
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

  String todayDatabaseDate() {
    final DateTime now = DateTime.now();

    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  bool medicationIsForToday(Map<String, dynamic> item) {
    final String repeat = value(
      item,
      'repeat_type',
      fallback: '',
    ).trim().toLowerCase();

    if (repeat.isEmpty) return true;

    final String normalized = repeat
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('_', '');

    if (normalized == 'everyday' ||
        normalized == 'daily' ||
        normalized == 'alldays') {
      return true;
    }

    final String today = currentDayName().toLowerCase();
    final String shortToday = today.substring(0, 3);

    final List<String> selectedDays = repeat
        .split(RegExp(r'[,;/|]'))
        .map((String day) => day.trim().toLowerCase())
        .where((String day) => day.isNotEmpty)
        .toList();

    return selectedDays.any(
      (String day) =>
          day == today ||
          (day.length >= 3 && day.substring(0, 3) == shortToday),
    );
  }

  bool appointmentIsToday(Map<String, dynamic> item) {
    final String rawDate = value(item, 'appointment_date', fallback: '').trim();

    if (rawDate.length < 10) return false;

    return rawDate.substring(0, 10) == todayDatabaseDate();
  }

  Future<void> loadDetails() async {
    setState(() {
      loading = true;
    });

    try {
      final Uri medicationUrl = Uri.parse(
        'http://10.0.2.2/'
        'wellkin_api/'
        'get_medication.php'
        '?family_records_id='
        '${widget.familyRecordsId}'
        '&disease_name='
        '${Uri.encodeQueryComponent(widget.diseaseName)}',
      );

      final Uri appointmentUrl = Uri.parse(
        'http://10.0.2.2/'
        'wellkin_api/'
        'get_appointments.php'
        '?family_records_id='
        '${widget.familyRecordsId}'
        '&disease_name='
        '${Uri.encodeQueryComponent(widget.diseaseName)}',
      );

      final http.Response medResponse = await http.get(medicationUrl);

      final http.Response appResponse = await http.get(appointmentUrl);

      if (!mounted) return;

      setState(() {
        final List<Map<String, dynamic>> allMedications =
            medResponse.statusCode == 200
            ? decodeList(medResponse.body)
            : <Map<String, dynamic>>[];

        final List<Map<String, dynamic>> allAppointments =
            appResponse.statusCode == 200
            ? decodeList(appResponse.body)
            : <Map<String, dynamic>>[];

        medications = allMedications.where(medicationIsForToday).toList();

        appointments = allAppointments.where(appointmentIsToday).toList();

        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> openMedication() async {
    final dynamic saved = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MedicationScreen(
          familyRecordsId: widget.familyRecordsId,
          diseaseName: widget.diseaseName,
        ),
      ),
    );

    if (saved != null) {
      await loadDetails();
    }
  }

  Future<void> openAppointment() async {
    final dynamic saved = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AppointmentScreen(
          familyRecordsId: widget.familyRecordsId,
          diseaseName: widget.diseaseName,
        ),
      ),
    );

    if (saved != null) {
      await loadDetails();
    }
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 11, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Text(
                    widget.diseaseName,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(width: double.infinity, height: 2.1, color: Colors.black),
          const SizedBox(height: 9),
          Text(
            widget.parentType,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Today,',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                currentDayName(),
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget statusIcon(bool isDone) {
    return CircleAvatar(
      radius: 10,
      backgroundColor: isDone ? Colors.green : Colors.redAccent,
      child: Icon(
        isDone ? Icons.check : Icons.close,
        size: 14,
        color: Colors.white,
      ),
    );
  }

  Widget sectionTitle({required String title, required VoidCallback onAdd}) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onAdd,
          child: const CircleAvatar(
            radius: 11,
            backgroundColor: darkMint,
            child: Icon(Icons.add, color: Colors.white, size: 16),
          ),
        ),
      ],
    );
  }

  Widget taskCard({
    required Map<String, dynamic> item,
    required String timeKey,
    required String iconPath,
    required String titleKey,
    required String secondKey,
    required String thirdKey,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.fromLTRB(5, 7, 7, 7),
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          statusIcon(completed(item)),
          const SizedBox(width: 7),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 58,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: mint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            formatTime(value(item, timeKey, fallback: '--:--')),
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Image.asset(iconPath, width: 24, height: 24),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value(item, titleKey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          value(item, secondKey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          value(item, thirdKey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
      return const Expanded(child: Center(child: CircularProgressIndicator()));
    }

    return Expanded(
      child: RefreshIndicator(
        onRefresh: loadDetails,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(19, 12, 19, 24),
          children: [
            sectionTitle(title: 'Medication', onAdd: openMedication),
            const SizedBox(height: 6),
            if (medications.isEmpty)
              const Text('No medication record.')
            else
              ...medications.map(
                (Map<String, dynamic> item) => taskCard(
                  item: item,
                  timeKey: 'medication_time',
                  iconPath: 'assets/pillsIcon.png',
                  titleKey: 'medication_name',
                  secondKey: 'per_intake',
                  thirdKey: 'meal_time',
                ),
              ),
            const SizedBox(height: 10),
            sectionTitle(title: 'Appointment', onAdd: openAppointment),
            const SizedBox(height: 6),
            if (appointments.isEmpty)
              const Text('No appointment record.')
            else
              ...appointments.map(
                (Map<String, dynamic> item) => taskCard(
                  item: item,
                  timeKey: 'appointment_time',
                  iconPath: 'assets/takeNoteIcon.png',
                  titleKey: 'appointment_type',
                  secondKey: 'hospital',
                  thirdKey: 'person_in_charge',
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
      body: SafeArea(child: Column(children: [header(), content()])),
    );
  }
}
