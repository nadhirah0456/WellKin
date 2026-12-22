import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../widgets/admin_bottom_nav.dart';
import 'assign_caregiver_screen.dart';
import 'given_access_screen.dart';

class CaregiverManagementScreen extends StatefulWidget {
  const CaregiverManagementScreen({super.key});

  @override
  State<CaregiverManagementScreen> createState() =>
      _CaregiverManagementScreenState();
}

class _CaregiverManagementScreenState extends State<CaregiverManagementScreen> {
  static const Color mintColor = Color(0xFFC8EEEA);

  static const Color darkMintColor = Color(0xFF49C8C1);

  static const Color purpleColor = Color(0xFF7040FF);

  static const Color pageBackground = Color(0xFFFDFDFD);

  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> caregivers = [];
  List<Map<String, dynamic>> filteredCaregivers = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    fetchCaregivers();

    searchController.addListener(filterCaregivers);
  }

  @override
  void dispose() {
    searchController.removeListener(filterCaregivers);

    searchController.dispose();

    super.dispose();
  }

  Future<void> fetchCaregivers() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final Uri url = Uri.parse('${ApiConfig.baseUrl}/get_caregivers.php');

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      debugPrint('Caregiver response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned status '
          '${response.statusCode}.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response from PHP.');
      }

      if (decoded['success'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load caregivers.',
        );
      }

      final dynamic rawCaregivers = decoded['caregivers'];

      final List<Map<String, dynamic>> loadedCaregivers = rawCaregivers is List
          ? rawCaregivers
                .whereType<Map>()
                .map(
                  (Map item) => item.map((dynamic key, dynamic value) {
                    return MapEntry(key.toString(), value);
                  }),
                )
                .toList()
          : [];

      if (!mounted) return;

      setState(() {
        caregivers = loadedCaregivers;
        filteredCaregivers = List<Map<String, dynamic>>.from(loadedCaregivers);

        isLoading = false;
      });
    } catch (error) {
      debugPrint('Fetch caregivers error: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;

        errorMessage =
            'Cannot load caregivers.\n\n'
            'Please check:\n'
            '• WAMP is green\n'
            '• get_caregivers.php exists\n'
            '• ApiConfig.baseUrl is correct\n\n'
            '$error';
      });
    }
  }

  void filterCaregivers() {
    final String keyword = searchController.text.trim().toLowerCase();

    setState(() {
      if (keyword.isEmpty) {
        filteredCaregivers = List<Map<String, dynamic>>.from(caregivers);

        return;
      }

      filteredCaregivers = caregivers.where((Map<String, dynamic> caregiver) {
        final String name = getValue(caregiver, 'name').toLowerCase();

        final String skills = getValue(
          caregiver,
          'speciality',
          fallback: '',
        ).toLowerCase();

        final String language = getValue(
          caregiver,
          'languages',
          fallback: '',
        ).toLowerCase();

        return name.contains(keyword) ||
            skills.contains(keyword) ||
            language.contains(keyword);
      }).toList();
    });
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

  int getCaregiverId(Map<String, dynamic> caregiver) {
    return int.tryParse(
          caregiver['id']?.toString() ??
              caregiver['caregiver_id']?.toString() ??
              '',
        ) ??
        -1;
  }

  Future<void> assignToFamily(Map<String, dynamic> caregiver) async {
    final int caregiverId = getCaregiverId(caregiver);

    if (caregiverId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid caregiver ID.'),
          backgroundColor: Colors.redAccent,
        ),
      );

      return;
    }

    final bool? changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AssignCaregiverScreen(caregiverId: caregiverId),
      ),
    );

    if (changed == true) {
      await fetchCaregivers();
    }
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
      child: Column(
        children: [
          const Text(
            'Caregiver\nManagement',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 29,
              height: 0.92,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 17),

          Container(width: double.infinity, height: 2.4, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: mintColor,
          borderRadius: BorderRadius.circular(17),
        ),
        child: TextField(
          controller: searchController,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 13,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            hintText: 'Search by name, skills or language',
            hintStyle: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 11,
              color: Colors.black54,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: Colors.black54,
            ),
            suffixIcon: searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      searchController.clear();
                    },
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
          ),
        ),
      ),
    );
  }

  Widget buildProfileImage(Map<String, dynamic> caregiver) {
    final String imageUrl = getValue(caregiver, 'image_url', fallback: '');

    if (imageUrl.isEmpty) {
      return Container(
        width: 72,
        height: 72,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.person_rounded,
          size: 48,
          color: Colors.black45,
        ),
      );
    }

    return ClipOval(
      child: Image.network(
        imageUrl,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) {
              return Container(
                width: 72,
                height: 72,
                color: Colors.white,
                child: const Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: Colors.black45,
                ),
              );
            },
      ),
    );
  }

  Widget buildInformationLine({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: RichText(
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 10.5,
            height: 1.15,
            color: Colors.black,
          ),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCaregiverCard(Map<String, dynamic> caregiver) {
    final String status = getValue(caregiver, 'status', fallback: 'Available');

    final bool available = status.toLowerCase() == 'available';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.fromLTRB(10, 11, 10, 10),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildProfileImage(caregiver),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getValue(caregiver, 'name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 4),

                    buildInformationLine(
                      label: 'ID',
                      value: getValue(
                        caregiver,
                        'caregiver_code',
                        fallback: getValue(caregiver, 'id'),
                      ),
                    ),

                    buildInformationLine(
                      label: 'Speciality',
                      value: getValue(caregiver, 'speciality'),
                    ),

                    buildInformationLine(
                      label: 'Languages',
                      value: getValue(caregiver, 'languages'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          Row(
            children: [
              Expanded(
                child: RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 10.5,
                      color: Colors.black,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Status: ',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: status,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: available ? Colors.green : Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(
                height: 30,
                child: FilledButton(
                  onPressed: available
                      ? () {
                          assignToFamily(caregiver);
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: purpleColor,
                    disabledBackgroundColor: Colors.grey,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'Assign to Family',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildLoading() {
    return const Expanded(
      child: Center(child: CircularProgressIndicator(color: darkMintColor)),
    );
  }

  Widget buildError() {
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

              const SizedBox(height: 18),

              FilledButton.icon(
                onPressed: fetchCaregivers,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return Expanded(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(30),
        children: const [
          SizedBox(height: 80),

          Icon(
            Icons.health_and_safety_outlined,
            size: 56,
            color: Colors.black38,
          ),

          SizedBox(height: 14),

          Text(
            'No caregivers found.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 15,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCaregiverList() {
    if (filteredCaregivers.isEmpty) {
      return buildEmptyState();
    }

    return Expanded(
      child: RefreshIndicator(
        color: darkMintColor,
        onRefresh: fetchCaregivers,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(15, 3, 15, 20),
          itemCount: filteredCaregivers.length,
          itemBuilder: (BuildContext context, int index) {
            return buildCaregiverCard(filteredCaregivers[index]);
          },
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
          children: [
            buildHeader(),

            buildSearchBar(),

            if (isLoading)
              buildLoading()
            else if (errorMessage != null)
              buildError()
            else
              buildCaregiverList(),
          ],
        ),
      ),

      bottomNavigationBar: const AdminBottomNav(currentIndex: 4),
    );
  }
}
