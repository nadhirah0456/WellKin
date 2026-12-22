import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'admin_home_screen.dart';
import 'caregiver_details_screen.dart';
import 'caregiver_management_screen.dart';
import 'disease_detail_screen.dart';
import 'record_screen.dart';

class DiseaseManagementScreen extends StatefulWidget {
  const DiseaseManagementScreen({super.key});

  @override
  State<DiseaseManagementScreen> createState() =>
      _DiseaseManagementScreenState();
}

class _DiseaseManagementScreenState extends State<DiseaseManagementScreen> {
  static const Color mint = Color(0xFFC8EEEA);

  bool loading = true;
  String? errorMessage;
  List<Map<String, dynamic>> families = [];

  @override
  void initState() {
    super.initState();
    loadDiseases();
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

  String value(Map<String, dynamic> item, String key, {String fallback = '-'}) {
    final String text = item[key]?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  Future<void> loadDiseases() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2/wellkin_api/get_admin_diseases.php'),
      );

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to load diseases.'
              : 'Invalid response.',
        );
      }

      if (!mounted) return;

      setState(() {
        families = asMapList(decoded['families']);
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

  Future<void> openDisease(
    Map<String, dynamic> family,
    String diseaseName,
  ) async {
    final int familyId =
        int.tryParse(family['family_records_id']?.toString() ?? '') ?? 0;

    if (familyId <= 0) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiseaseDetailScreen(
          familyRecordsId: familyId,
          diseaseName: diseaseName,
          parentType: value(family, 'family_name', fallback: 'Parent'),
        ),
      ),
    );

    await loadDiseases();
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      child: Column(
        children: [
          const Text(
            'Disease',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 15),
          Container(height: 2.4, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildFamily(Map<String, dynamic> family) {
    final diseases = asMapList(family['diseases']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Text(
            value(family, 'family_name'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          if (diseases.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: mint,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Text(
                'No disease recorded',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            )
          else
            ...diseases.map(
              (disease) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: InkWell(
                  onTap: () =>
                      openDisease(family, value(disease, 'disease_name')),
                  borderRadius: BorderRadius.circular(17),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: mint,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Text(
                      value(disease, 'disease_name'),
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget navItem({
    required String imagePath,
    required String label,
    required Widget destination,
    required bool active,
  }) {
    return Expanded(
      child: InkWell(
        onTap: active
            ? null
            : () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => destination),
                );
              },
        child: SizedBox(
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 29,
                height: 29,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: active ? mint : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(imagePath),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(fontFamily: 'Fredoka', fontSize: 7.2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget bottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 59,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: .16)),
          ),
        ),
        child: Row(
          children: [
            navItem(
              imagePath: 'assets/homeIcon.png',
              label: 'Home',
              destination: const AdminHomeScreen(),
              active: false,
            ),
            navItem(
              imagePath: 'assets/personIcon.png',
              label: 'Record',
              destination: const AdminRecordScreen(),
              active: false,
            ),
            navItem(
              imagePath: 'assets/diseaseIcon.png',
              label: 'Disease',
              destination: const DiseaseManagementScreen(),
              active: true,
            ),
            navItem(
              imagePath: 'assets/caregiverIcon.png',
              label: 'Caregiver',
              destination: const CaregiverDetailsScreen(),
              active: false,
            ),
            navItem(
              imagePath: 'assets/manageIcon.png',
              label: 'Manage',
              destination: const CaregiverManagementScreen(),
              active: false,
            ),
            Expanded(
              child: InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Admin Access page is not ready yet.'),
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 29,
                      height: 29,
                      child: Image.asset('assets/accessIcon.png'),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Access',
                      style: TextStyle(fontFamily: 'Fredoka', fontSize: 7.2),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            buildHeader(),
            if (loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (errorMessage != null)
              Expanded(
                child: Center(
                  child: Text(errorMessage!, textAlign: TextAlign.center),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: loadDiseases,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                    itemCount: families.length,
                    itemBuilder: (_, index) {
                      return buildFamily(families[index]);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigation(),
    );
  }
}
