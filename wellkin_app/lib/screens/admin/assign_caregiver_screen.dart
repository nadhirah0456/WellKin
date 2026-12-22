import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

class AssignCaregiverScreen extends StatefulWidget {
  final int caregiverId;

  const AssignCaregiverScreen({super.key, required this.caregiverId});

  @override
  State<AssignCaregiverScreen> createState() {
    return _AssignCaregiverScreenState();
  }
}

class _AssignCaregiverScreenState extends State<AssignCaregiverScreen> {
  static const Color mintColor = Color(0xFFC8EEEA);

  static const Color darkMintColor = Color(0xFF49C8C1);

  static const Color blueColor = Color(0xFF3049F4);

  final TextEditingController searchController = TextEditingController();

  Map<String, dynamic>? caregiver;

  List<Map<String, dynamic>> familyRecords = [];
  List<Map<String, dynamic>> filteredFamilyRecords = [];

  final Set<int> selectedFamilyIds = <int>{};

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    searchController.addListener(filterFamilyRecords);

    fetchAssignableFamilyRecords();
  }

  @override
  void dispose() {
    searchController.removeListener(filterFamilyRecords);

    searchController.dispose();

    super.dispose();
  }

  Future<void> fetchAssignableFamilyRecords() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final Uri url = Uri.parse(
        '${ApiConfig.baseUrl}/'
        'get_assignable_family_records.php'
        '?caregiver_id=${widget.caregiverId}',
      );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      debugPrint('Assignable records response: ${response.body}');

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
          decoded['message']?.toString() ?? 'Unable to load family records.',
        );
      }

      final Map<String, dynamic> loadedCaregiver = decoded['caregiver'] is Map
          ? Map<String, dynamic>.from(decoded['caregiver'] as Map)
          : <String, dynamic>{};

      final dynamic rawRecords = decoded['family_records'];

      final List<Map<String, dynamic>> loadedRecords = rawRecords is List
          ? rawRecords
                .whereType<Map>()
                .map(
                  (Map item) => item.map((dynamic key, dynamic value) {
                    return MapEntry(key.toString(), value);
                  }),
                )
                .toList()
          : <Map<String, dynamic>>[];

      final Set<int> assignedIds = <int>{};

      for (final Map<String, dynamic> record in loadedRecords) {
        final int familyId = getFamilyId(record);

        final bool assigned =
            record['is_assigned'] == true ||
            record['is_assigned']?.toString() == '1';

        if (familyId > 0 && assigned) {
          assignedIds.add(familyId);
        }
      }

      if (!mounted) return;

      setState(() {
        caregiver = loadedCaregiver;

        familyRecords = loadedRecords;

        filteredFamilyRecords = List<Map<String, dynamic>>.from(loadedRecords);

        selectedFamilyIds
          ..clear()
          ..addAll(assignedIds);

        isLoading = false;
      });
    } catch (error) {
      debugPrint('Fetch assignable records error: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;

        errorMessage =
            'Cannot load family records.\n\n'
            'Please check:\n'
            '• WAMP is green\n'
            '• get_assignable_family_records.php exists\n'
            '• ApiConfig.baseUrl is correct\n\n'
            '$error';
      });
    }
  }

  void filterFamilyRecords() {
    final String keyword = searchController.text.trim().toLowerCase();

    setState(() {
      if (keyword.isEmpty) {
        filteredFamilyRecords = List<Map<String, dynamic>>.from(familyRecords);

        return;
      }

      filteredFamilyRecords = familyRecords.where((
        Map<String, dynamic> record,
      ) {
        final String patientName = getValue(
          record,
          'patient_name',
          fallback: '',
        ).toLowerCase();

        final String diseases = getValue(
          record,
          'diseases',
          fallback: '',
        ).toLowerCase();

        final String service = getValue(
          record,
          'service',
          fallback: '',
        ).toLowerCase();

        final String ownerName = getValue(
          record,
          'account_owner_name',
          fallback: '',
        ).toLowerCase();

        final String familyId = getFamilyId(record).toString();

        return patientName.contains(keyword) ||
            diseases.contains(keyword) ||
            service.contains(keyword) ||
            ownerName.contains(keyword) ||
            familyId.contains(keyword);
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

  int getFamilyId(Map<String, dynamic> record) {
    return int.tryParse(
          record['family_records_id']?.toString() ??
              record['id']?.toString() ??
              '',
        ) ??
        -1;
  }

  void toggleFamilySelection(int familyRecordsId) {
    setState(() {
      if (selectedFamilyIds.contains(familyRecordsId)) {
        selectedFamilyIds.remove(familyRecordsId);
      } else {
        selectedFamilyIds.add(familyRecordsId);
      }
    });
  }

  Future<void> saveAssignments() async {
    if (isSaving) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Save Assignment',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            selectedFamilyIds.isEmpty
                ? 'Remove all active family assignments '
                      'from this caregiver?'
                : 'Assign this caregiver to '
                      '${selectedFamilyIds.length} '
                      'selected family member(s)?',
            style: const TextStyle(fontFamily: 'Fredoka'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: blueColor),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      isSaving = true;
    });

    try {
      final Map<String, dynamic> requestBody = <String, dynamic>{
        'caregiver_id': widget.caregiverId,
        'family_records_ids': selectedFamilyIds.toList(),
        'notes': 'Assigned through admin mobile application',
      };

      final http.Response response = await http.post(
        Uri.parse(
          '${ApiConfig.baseUrl}/'
          'save_caregiver_assignments.php',
        ),
        headers: const <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      debugPrint('Save assignments response: ${response.body}');

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to save assignments.'
              : 'Invalid response from PHP.',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decoded['message']?.toString() ?? 'Assignments saved successfully.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 18, 0),
      child: Column(
        children: <Widget>[
          Stack(
            alignment: Alignment.center,
            children: <Widget>[
              const Center(
                child: Text(
                  'Assign\nCaregiver',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 28,
                    height: 0.92,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 21,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(width: double.infinity, height: 2.4, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildCaregiverImage() {
    final String imageUrl = caregiver == null
        ? ''
        : getValue(caregiver!, 'image_url', fallback: '');

    if (imageUrl.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          imageUrl,
          width: 66,
          height: 66,
          fit: BoxFit.cover,
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) {
                return buildDefaultAvatar();
              },
        ),
      );
    }

    return buildDefaultAvatar();
  }

  Widget buildDefaultAvatar() {
    return Container(
      width: 66,
      height: 66,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.person_rounded, size: 48, color: Colors.black54),
    );
  }

  Widget buildCaregiverCard() {
    if (caregiver == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(17, 10, 17, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: <Widget>[
          buildCaregiverImage(),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  getValue(caregiver!, 'name'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Speciality: '
                  '${getValue(caregiver!, 'speciality')}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 11,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Status: '
                  '${getValue(caregiver!, 'status')}',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSearchBar() {
    return Container(
      height: 43,
      margin: const EdgeInsets.fromLTRB(17, 2, 17, 10),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(17),
      ),
      child: TextField(
        controller: searchController,
        style: const TextStyle(fontFamily: 'Fredoka', fontSize: 12.5),
        decoration: InputDecoration(
          hintText: 'Search family name, patient ID',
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
        ),
      ),
    );
  }

  Widget buildFamilyCard(Map<String, dynamic> record) {
    final int familyId = getFamilyId(record);

    final bool selected = selectedFamilyIds.contains(familyId);

    return InkWell(
      onTap: () {
        toggleFamilySelection(familyId);
      },
      borderRadius: BorderRadius.circular(17),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(9, 10, 11, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? darkMintColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Checkbox(
              value: selected,
              activeColor: darkMintColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: (_) {
                toggleFamilySelection(familyId);
              },
            ),
            const SizedBox(width: 3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Patient: '
                    '${getValue(record, 'patient_name')}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Disease: '
                    '${getValue(record, 'diseases', fallback: 'No disease recorded')}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 10.5,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Service: '
                    '${getValue(record, 'service')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Patient ID: $familyId',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 9.5,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFamilyList() {
    if (filteredFamilyRecords.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text(
            'No family records found.',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: Container(
        margin: const EdgeInsets.fromLTRB(17, 0, 17, 8),
        padding: const EdgeInsets.fromLTRB(9, 10, 9, 4),
        decoration: BoxDecoration(
          color: mintColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: ListView.builder(
          itemCount: filteredFamilyRecords.length,
          itemBuilder: (BuildContext context, int index) {
            return buildFamilyCard(filteredFamilyRecords[index]);
          },
        ),
      ),
    );
  }

  Widget buildSaveButton() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 5, 22, 12),
        child: SizedBox(
          width: double.infinity,
          height: 44,
          child: FilledButton(
            onPressed: isSaving ? null : saveAssignments,
            style: FilledButton.styleFrom(
              backgroundColor: blueColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: isSaving
                ? const SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    selectedFamilyIds.isEmpty
                        ? 'Remove Assignments'
                        : 'Assign Selected '
                              '(${selectedFamilyIds.length})',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget buildError() {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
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
                onPressed: fetchAssignableFamilyRecords,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              ),
            ],
          ),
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
          children: <Widget>[
            buildHeader(),
            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: darkMintColor),
                ),
              )
            else if (errorMessage != null)
              buildError()
            else ...<Widget>[
              buildCaregiverCard(),
              buildSearchBar(),
              buildFamilyList(),
              buildSaveButton(),
            ],
          ],
        ),
      ),
    );
  }
}
