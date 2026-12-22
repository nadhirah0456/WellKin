import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'caregiver_disease_detail_screen.dart';
import 'caregiver_home_screen.dart';
import 'caregiver_record_screen.dart';

class CaregiverDiseaseScreen extends StatefulWidget {
  final int caregiverId;
  final String caregiverName;

  const CaregiverDiseaseScreen({
    super.key,
    required this.caregiverId,
    required this.caregiverName,
  });

  @override
  State<CaregiverDiseaseScreen> createState() => _CaregiverDiseaseScreenState();
}

class _CaregiverDiseaseScreenState extends State<CaregiverDiseaseScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color darkMint = Color(0xFF49C8C1);
  static const Color pageBackground = Color(0xFFFDFDFD);

  bool loading = true;
  String? errorMessage;

  List<Map<String, dynamic>> familyRecords = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    loadDiseases();
  }

  List<Map<String, dynamic>> asMapList(dynamic value) {
    if (value is! List) {
      return <Map<String, dynamic>>[];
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

  int familyIdOf(Map<String, dynamic> family) {
    return int.tryParse(
          itemValue(family, 'family_records_id', fallback: '0'),
        ) ??
        0;
  }

  Future<void> loadDiseases() async {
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
            'get_caregiver_diseases.php',
          ).replace(
            queryParameters: <String, String>{
              'caregiver_id': widget.caregiverId.toString(),
            },
          );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      if (response.body.trim().isEmpty) {
        throw Exception(
          'get_caregiver_diseases.php returned an empty response.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to load diseases.'
              : 'Invalid server response.',
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        familyRecords = asMapList(decoded['family_records']);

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

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: <Widget>[
          const SizedBox(
            height: 50,
            child: Center(
              child: Text(
                'Disease',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Container(width: double.infinity, height: 2.3, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildDiseaseCard({
    required Map<String, dynamic> family,
    required Map<String, dynamic> disease,
  }) {
    final int familyRecordsId = familyIdOf(family);

    final String patientName = itemValue(family, 'patient_name');

    final String diseaseName = itemValue(disease, 'disease_name');

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CaregiverDiseaseDetailScreen(
              caregiverId: widget.caregiverId,
              caregiverName: widget.caregiverName,
              familyRecordsId: familyRecordsId,
              patientName: patientName,
              diseaseName: diseaseName,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                diseaseName,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: Colors.black54,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFamilySection(Map<String, dynamic> family) {
    final String patientName = itemValue(family, 'patient_name');

    final List<Map<String, dynamic>> diseases = asMapList(family['diseases']);

    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      child: Column(
        children: <Widget>[
          Text(
            patientName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 11),
          if (diseases.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: mint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'No disease recorded.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            )
          else
            ...diseases.map(
              (Map<String, dynamic> disease) =>
                  buildDiseaseCard(family: family, disease: disease),
            ),
        ],
      ),
    );
  }

  Widget buildNavigationItem({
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
            children: <Widget>[
              Container(
                width: 39,
                height: 39,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selected ? mint : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(iconPath, fit: BoxFit.contain),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 9,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: Colors.black,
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
          children: <Widget>[
            buildNavigationItem(
              iconPath: 'assets/homeIcon.png',
              label: 'Home',
              selected: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaregiverHomeScreen(
                      caregiverId: widget.caregiverId,
                      caregiverName: widget.caregiverName,
                    ),
                  ),
                );
              },
            ),
            buildNavigationItem(
              iconPath: 'assets/diseaseIcon.png',
              label: 'Disease',
              selected: true,
              onTap: loadDiseases,
            ),
            buildNavigationItem(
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
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: loadDiseases,
                  child: const Text('Try Again'),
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
        onRefresh: loadDiseases,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 25),
          children: familyRecords.isEmpty
              ? const <Widget>[
                  SizedBox(height: 110),
                  Text(
                    'No assigned family records.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ]
              : familyRecords.map(buildFamilySection).toList(),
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
        child: Column(children: <Widget>[buildHeader(), buildContent()]),
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}
