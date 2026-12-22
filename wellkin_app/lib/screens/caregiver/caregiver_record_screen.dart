import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'caregiver_disease_screen.dart';
import 'caregiver_home_screen.dart';
import 'caregiver_record_detail_screen.dart';

class CaregiverRecordScreen extends StatefulWidget {
  final int caregiverId;
  final String caregiverName;

  const CaregiverRecordScreen({
    super.key,
    required this.caregiverId,
    required this.caregiverName,
  });

  @override
  State<CaregiverRecordScreen> createState() => _CaregiverRecordScreenState();
}

class _CaregiverRecordScreenState extends State<CaregiverRecordScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color darkMint = Color(0xFF49C8C1);
  static const Color pageBackground = Color(0xFFFDFDFD);

  bool loading = true;
  String? errorMessage;

  List<Map<String, dynamic>> families = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    loadRecords();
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

  Future<void> loadRecords() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final Uri url =
          Uri.parse(
            'http://10.0.2.2/wellkin_api/'
            'get_caregiver_records.php',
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
          'get_caregiver_records.php returned an empty response.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ??
                    'Unable to load family records.'
              : 'Invalid server response.',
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

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: <Widget>[
          const SizedBox(
            height: 50,
            child: Center(
              child: Text(
                'Record',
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

  Widget buildFamilyCard(Map<String, dynamic> family) {
    final String ownerName = itemValue(family, 'account_owner_name');

    final int userId =
        int.tryParse(itemValue(family, 'user_id', fallback: '0')) ?? 0;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CaregiverRecordDetailScreen(
              caregiverId: widget.caregiverId,
              caregiverName: widget.caregiverName,
              userId: userId,
              accountOwnerName: ownerName,
              familyMembers: asMapList(family['family_members']),
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                ownerName,
                textAlign: TextAlign.center,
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
              size: 14,
              color: Colors.black54,
            ),
          ],
        ),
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
            buildNavigationItem(
              iconPath: 'assets/personIcon.png',
              label: 'Record',
              selected: true,
              onTap: loadRecords,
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
                  onPressed: loadRecords,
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
        onRefresh: loadRecords,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 25),
          children: families.isEmpty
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
              : families.map(buildFamilyCard).toList(),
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
