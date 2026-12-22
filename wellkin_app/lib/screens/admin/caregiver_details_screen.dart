import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'admin_home_screen.dart';
import 'caregiver_management_screen.dart';
import 'caregiver_record_screen.dart';
import 'disease_management_screen.dart';
import 'record_screen.dart';

class CaregiverDetailsScreen extends StatefulWidget {
  const CaregiverDetailsScreen({super.key});

  @override
  State<CaregiverDetailsScreen> createState() => _CaregiverDetailsScreenState();
}

class _CaregiverDetailsScreenState extends State<CaregiverDetailsScreen> {
  static const Color mintColor = Color(0xFFC8EEEA);
  static const Color activeMint = Color(0xFF7ED8D1);
  static const Color pageBackground = Color(0xFFFDFDFD);

  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> caregivers = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> filteredCaregivers = <Map<String, dynamic>>[];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    searchController.addListener(_filterCaregivers);
    _fetchCaregiverSchedules();
  }

  @override
  void dispose() {
    searchController.removeListener(_filterCaregivers);
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _asMapList(dynamic value) {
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

  String _text(Map<String, dynamic> data, String key, {String fallback = '-'}) {
    final String value = data[key]?.toString().trim() ?? '';
    return value.isEmpty ? fallback : value;
  }

  String _formatTime(String rawTime) {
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

    final int hour12 = hour == 0
        ? 12
        : hour > 12
        ? hour - 12
        : hour;

    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> _fetchCaregiverSchedules() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final http.Response response = await http
          .get(
            Uri.parse(
              'http://10.0.2.2/wellkin_api/get_caregiver_schedules.php',
            ),
          )
          .timeout(const Duration(seconds: 15));

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ??
                    'Unable to load caregiver schedules.'
              : 'Invalid PHP response.',
        );
      }

      final List<Map<String, dynamic>> loadedCaregivers = _asMapList(
        decoded['caregivers'],
      );

      if (!mounted) {
        return;
      }

      setState(() {
        caregivers = loadedCaregivers;
        filteredCaregivers = List<Map<String, dynamic>>.from(loadedCaregivers);
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        errorMessage =
            'Cannot load caregiver schedules.\n\n'
            'Check WAMP and get_caregiver_schedules.php.\n\n'
            '$error';
      });
    }
  }

  void _filterCaregivers() {
    final String keyword = searchController.text.trim().toLowerCase();

    setState(() {
      if (keyword.isEmpty) {
        filteredCaregivers = List<Map<String, dynamic>>.from(caregivers);
        return;
      }

      filteredCaregivers = caregivers.where((Map<String, dynamic> caregiver) {
        final String caregiverName = _text(
          caregiver,
          'name',
          fallback: '',
        ).toLowerCase();

        final List<Map<String, dynamic>> medicationRows = _asMapList(
          caregiver['medications'],
        );

        return caregiverName.contains(keyword) ||
            medicationRows.any((Map<String, dynamic> medication) {
              final String patientName = _text(
                medication,
                'patient_name',
                fallback: '',
              ).toLowerCase();

              final String medicineName = _text(
                medication,
                'medication_name',
                fallback: '',
              ).toLowerCase();

              return patientName.contains(keyword) ||
                  medicineName.contains(keyword);
            });
      }).toList();
    });
  }

  Future<void> _openAddCaregiver() async {
    final bool? changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CaregiverRecordScreen()),
    );

    if (changed == true) {
      await _fetchCaregiverSchedules();
    }
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      child: Column(
        children: [
          const Text(
            'Caregiver',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 15),
          Container(width: double.infinity, height: 2.4, color: Colors.black),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 42,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(21),
      ),
      child: TextField(
        controller: searchController,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 12.5,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          hintText: 'Search by name, patient data',
          hintStyle: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 11.5,
            color: Colors.black54,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: Colors.black,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 40,
          ),
          suffixIcon: searchController.text.isEmpty
              ? null
              : IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: searchController.clear,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.only(top: 1, right: 10),
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 66,
      height: 66,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.person_rounded, size: 46, color: Colors.black45),
    );
  }

  Widget _buildAvatar(Map<String, dynamic> caregiver) {
    final String imageUrl = _text(caregiver, 'image_url', fallback: '');

    if (imageUrl.isEmpty) {
      return _buildDefaultAvatar();
    }

    return ClipOval(
      child: Image.network(
        imageUrl,
        width: 66,
        height: 66,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return _buildDefaultAvatar();
        },
      ),
    );
  }

  Widget _buildMedicationRow(Map<String, dynamic> medication) {
    return Container(
      margin: const EdgeInsets.only(top: 7),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: mintColor,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    _formatTime(
                      _text(medication, 'medication_time', fallback: ''),
                    ),
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  _text(medication, 'patient_name', fallback: 'Patient'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12.2,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 2,
            height: 68,
            margin: const EdgeInsets.symmetric(horizontal: 11),
            color: Colors.black,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _text(
                      medication,
                      'medication_name',
                      fallback: 'Medication',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13.5,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _text(medication, 'per_intake', fallback: '-'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 12.2,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _text(medication, 'meal_time', fallback: '-'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 12.2,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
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

  Widget _buildCaregiverCard(Map<String, dynamic> caregiver) {
    final List<Map<String, dynamic>> medications = _asMapList(
      caregiver['medications'],
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _buildAvatar(caregiver),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _text(caregiver, 'name'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
                if (medications.isEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 9),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text(
                      'No medication scheduled.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 13.2,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  )
                else
                  ...medications.map(_buildMedicationRow),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator(color: activeMint)),
      );
    }

    if (errorMessage != null) {
      return Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 42,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 10),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _fetchCaregiverSchedules,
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
      child: Stack(
        children: [
          RefreshIndicator(
            color: activeMint,
            onRefresh: _fetchCaregiverSchedules,
            child: filteredCaregivers.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 100),
                      Icon(
                        Icons.person_search_rounded,
                        size: 45,
                        color: Colors.black38,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No caregiver medication records found.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 75),
                    itemCount: filteredCaregivers.length,
                    itemBuilder: (BuildContext context, int index) {
                      return _buildCaregiverCard(filteredCaregivers[index]);
                    },
                  ),
          ),
          Positioned(
            right: 18,
            bottom: 12,
            child: FloatingActionButton.small(
              heroTag: 'caregiver_details_add',
              backgroundColor: const Color(0xFF43C9C2),
              foregroundColor: Colors.white,
              elevation: 3,
              onPressed: _openAddCaregiver,
              child: const Icon(Icons.add_rounded, size: 26),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String imagePath,
    required String label,
    required Widget destination,
    required bool isActive,
  }) {
    return Expanded(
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
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 29,
                height: 29,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isActive ? mintColor : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Icon(
                      Icons.image_not_supported_outlined,
                      size: 18,
                      color: Colors.black,
                    );
                  },
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 7.2,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 59,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: 0.16)),
          ),
        ),
        child: Row(
          children: [
            _buildNavItem(
              imagePath: 'assets/homeIcon.png',
              label: 'Home',
              destination: const AdminHomeScreen(),
              isActive: false,
            ),
            _buildNavItem(
              imagePath: 'assets/personIcon.png',
              label: 'Record',
              destination: const AdminRecordScreen(),
              isActive: false,
            ),
            _buildNavItem(
              imagePath: 'assets/diseaseIcon.png',
              label: 'Disease',
              destination: const DiseaseManagementScreen(),
              isActive: false,
            ),
            _buildNavItem(
              imagePath: 'assets/caregiverIcon.png',
              label: 'Caregiver',
              destination: const CaregiverDetailsScreen(),
              isActive: true,
            ),
            _buildNavItem(
              imagePath: 'assets/manageIcon.png',
              label: 'Manage',
              destination: const CaregiverManagementScreen(),
              isActive: false,
            ),
            Expanded(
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
                  height: 58,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 29,
                        height: 29,
                        child: Image.asset(
                          'assets/accessIcon.png',
                          errorBuilder: (_, __, ___) {
                            return const Icon(
                              Icons.lock_outline_rounded,
                              size: 18,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Access',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 7.2,
                          color: Colors.black,
                        ),
                      ),
                    ],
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
      backgroundColor: pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [_buildHeader(), _buildSearchBar(), _buildBody()],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }
}
