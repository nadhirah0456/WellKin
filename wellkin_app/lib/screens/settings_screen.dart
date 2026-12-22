import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'record_screen.dart';
import 'home_screen.dart';
import 'disease_screen.dart';

class SettingsScreen extends StatefulWidget {
  final int userId;

  const SettingsScreen({super.key, required this.userId});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color green = Color(0xFF70DC4D);
  static const Color orange = Color(0xFFFFB84D);
  static const Color red = Color(0xFFFF6B6B);

  bool loading = true;

  List<Map<String, dynamic>> requests = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  List<Map<String, dynamic>> toMapList(dynamic value) {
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

  List<Map<String, dynamic>> byStatus(String status) {
    final Map<String, Map<String, dynamic>> unique =
        <String, Map<String, dynamic>>{};

    for (final Map<String, dynamic> request in requests) {
      if (request['status']?.toString() != status) {
        continue;
      }

      final String ic = request['ic_number']?.toString() ?? '';

      if (ic.isNotEmpty) {
        unique[ic] = request;
      }
    }

    return unique.values.toList();
  }

  Future<void> loadRequests() async {
    setState(() => loading = true);

    try {
      final Uri url =
          Uri.parse(
            '${ApiConfig.baseUrl}/'
            'get_given_access_status.php',
          ).replace(
            queryParameters: <String, String>{
              'owner_user_id': widget.userId.toString(),
            },
          );

      final http.Response response = await http.get(url);

      if (response.body.trim().isEmpty) {
        throw Exception(
          'get_given_access_status.php returned an empty response.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ??
                    'Unable to load access status.'
              : 'Invalid server response.',
        );
      }

      if (!mounted) return;

      setState(() {
        requests = toMapList(decoded['requests']);
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Widget buildNavItem({
    required String imagePath,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 66,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFFC8EEEA) : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return const Icon(Icons.settings_rounded, size: 21);
                      },
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 8,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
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
        height: 66,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: 0.20)),
          ),
        ),
        child: Row(
          children: <Widget>[
            buildNavItem(
              imagePath: 'assets/homeIcon.png',
              label: 'Home',
              active: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HomeScreen(userId: widget.userId),
                  ),
                );
              },
            ),
            buildNavItem(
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
            buildNavItem(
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
            buildNavItem(
              imagePath: 'assets/settingsIcon.png',
              label: 'Settings',
              active: true,
              onTap: loadRequests,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Column(
        children: <Widget>[
          const SizedBox(
            height: 50,
            child: Center(
              child: Text(
                'Settings',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Container(width: double.infinity, height: 2, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildSection({
    required String title,
    required List<Map<String, dynamic>> items,
    required Color color,
  }) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (Map<String, dynamic> item) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                item['ic_number']?.toString() ?? '-',
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> approved = byStatus('approved');

    final List<Map<String, dynamic>> pending = byStatus('pending');

    final List<Map<String, dynamic>> rejected = byStatus('rejected');

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            buildHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: loadRequests,
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
                        children: <Widget>[
                          buildSection(
                            title: 'Access Granted',
                            items: approved,
                            color: green,
                          ),
                          buildSection(
                            title: 'In process',
                            items: pending,
                            color: orange,
                          ),
                          buildSection(
                            title: 'Rejected',
                            items: rejected,
                            color: red,
                          ),
                          if (approved.isEmpty &&
                              pending.isEmpty &&
                              rejected.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 100),
                              child: Text(
                                'No access records.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 15,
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
      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}
