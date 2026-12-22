import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'disease_detail_screen.dart';
import 'given_access_screen.dart';
import 'home_screen.dart';
import 'record_details_screen.dart';
import 'record_screen.dart';
import 'settings_screen.dart';

class DiseaseScreen extends StatefulWidget {
  final int userId;

  const DiseaseScreen({super.key, required this.userId});

  @override
  State<DiseaseScreen> createState() => _DiseaseScreenState();
}

class _DiseaseScreenState extends State<DiseaseScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color darkMint = Color(0xFF49C8C1);
  static const Color pageBackground = Color(0xFFFDFDFD);

  bool loading = true;
  String? errorMessage;

  List<Map<String, dynamic>> dadDiseases = [];
  List<Map<String, dynamic>> momDiseases = [];

  int dadFamilyId = 0;
  int momFamilyId = 0;

  @override
  void initState() {
    super.initState();
    loadDiseases();
  }

  List<Map<String, dynamic>> convertToMapList(dynamic value) {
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

  String diseaseName(Map<String, dynamic> disease) {
    final String name = disease['disease']?.toString().trim() ?? '';

    return name.isEmpty ? 'Unknown disease' : name;
  }

  int familyIdFrom(Map<String, dynamic> disease) {
    return int.tryParse(disease['family_records_id']?.toString() ?? '0') ?? 0;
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
      final Uri url = Uri.parse('http://10.0.2.2/wellkin_api/get_disease.php')
          .replace(
            queryParameters: <String, String>{
              'user_id': widget.userId.toString(),
            },
          );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      if (response.body.trim().isEmpty) {
        throw Exception('get_disease.php returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('get_disease.php returned an invalid response.');
      }

      final List<Map<String, dynamic>> loadedDad = convertToMapList(
        decoded['dad'],
      );

      final List<Map<String, dynamic>> loadedMom = convertToMapList(
        decoded['mom'],
      );

      int loadedDadFamilyId = 0;
      int loadedMomFamilyId = 0;

      if (loadedDad.isNotEmpty) {
        loadedDadFamilyId = familyIdFrom(loadedDad.first);
      }

      if (loadedMom.isNotEmpty) {
        loadedMomFamilyId = familyIdFrom(loadedMom.first);
      }

      if (!mounted) {
        return;
      }

      setState(() {
        dadDiseases = loadedDad;
        momDiseases = loadedMom;
        dadFamilyId = loadedDadFamilyId;
        momFamilyId = loadedMomFamilyId;
        loading = false;
      });
    } on FormatException {
      if (!mounted) {
        return;
      }

      setState(() {
        loading = false;
        errorMessage =
            'get_disease.php returned HTML instead of JSON. '
            'Check the PHP file and database connection.';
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
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 0),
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
          Container(width: double.infinity, height: 2.2, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildDiseaseCard({
    required Map<String, dynamic> disease,
    required String parentType,
  }) {
    final String name = diseaseName(disease);
    final int familyRecordsId = familyIdFrom(disease);

    return InkWell(
      onTap: () {
        if (familyRecordsId <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid family record ID.'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DiseaseDetailScreen(
              familyRecordsId: familyRecordsId,
              diseaseName: name,
              parentType: parentType,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          name,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 14,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget buildParentSection({
    required String parentType,
    required List<Map<String, dynamic>> diseases,
  }) {
    return Column(
      children: <Widget>[
        Text(
          parentType,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 13),
        if (diseases.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: mint,
              borderRadius: BorderRadius.circular(15),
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
                buildDiseaseCard(disease: disease, parentType: parentType),
          ),
      ],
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 35,
              height: 35,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: selected ? mint : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Image.asset(iconPath, fit: BoxFit.contain),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 7.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBottomNavigation() {
    final int accessFamilyId = dadFamilyId > 0 ? dadFamilyId : momFamilyId;

    return SafeArea(
      top: false,
      child: Container(
        height: 61,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: 0.16)),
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
                    builder: (_) => HomeScreen(userId: widget.userId),
                  ),
                );
              },
            ),
            buildNavigationItem(
              iconPath: 'assets/personIcon.png',
              label: 'Record',
              selected: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecordScreen(userId: widget.userId),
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
              iconPath: 'assets/accessIcon.png',
              label: 'Access',
              selected: false,
              onTap: () {
                if (accessFamilyId <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No family record is available.'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GivenAccessScreen(
                      userId: widget.userId,
                      familyRecordsId: accessFamilyId,
                    ),
                  ),
                );
              },
            ),
            buildNavigationItem(
              iconPath: 'assets/settingsIcon.png',
              label: 'Settings',
              selected: false,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(userId: widget.userId),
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
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Fredoka', fontSize: 13),
                ),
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
          padding: const EdgeInsets.fromLTRB(25, 24, 25, 28),
          children: <Widget>[
            buildParentSection(parentType: 'Dad', diseases: dadDiseases),
            const SizedBox(height: 33),
            buildParentSection(parentType: 'Mom', diseases: momDiseases),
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
        child: Column(children: <Widget>[buildHeader(), buildContent()]),
      ),
      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}
