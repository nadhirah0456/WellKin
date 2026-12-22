import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class RecordDetailsScreen extends StatefulWidget {
  final int userId;
  final String recordType;

  const RecordDetailsScreen({
    super.key,
    required this.userId,
    required this.recordType,
  });

  @override
  State<RecordDetailsScreen> createState() => _RecordDetailsScreenState();
}

class _RecordDetailsScreenState extends State<RecordDetailsScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color darkMint = Color(0xFF49C8C1);

  bool loading = true;
  String? errorMessage;

  Map<String, dynamic> record = <String, dynamic>{};

  bool get isCaregiver => widget.recordType.toLowerCase() == 'caregiver';

  String get pageTitle {
    switch (widget.recordType.toLowerCase()) {
      case 'dad':
        return 'Dad';
      case 'mom':
        return 'Mom';
      default:
        return 'Caregiver';
    }
  }

  @override
  void initState() {
    super.initState();
    fetchRecord();
  }

  Map<String, dynamic> convertMap(dynamic value) {
    if (value is! Map) {
      return <String, dynamic>{};
    }

    return value.map(
      (dynamic key, dynamic value) => MapEntry(key.toString(), value),
    );
  }

  List<Map<String, dynamic>> convertList(dynamic value) {
    if (value is! List) {
      return <Map<String, dynamic>>[];
    }

    return value.whereType<Map>().map(convertMap).toList();
  }

  Future<void> fetchRecord() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      if (isCaregiver) {
        await fetchCaregiver();
      } else {
        await fetchParent();
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = error.toString();
      });
    }
  }

  Future<void> fetchParent() async {
    final Uri url = Uri.parse('${ApiConfig.baseUrl}/get_family_record.php')
        .replace(
          queryParameters: <String, String>{
            'user_id': widget.userId.toString(),
          },
        );

    final http.Response response = await http
        .get(url)
        .timeout(const Duration(seconds: 15));

    if (response.body.trim().isEmpty) {
      throw Exception('get_family_record.php returned an empty response.');
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map) {
      throw Exception('Invalid response from get_family_record.php.');
    }

    final Map<String, dynamic> parent = convertMap(
      decoded[widget.recordType.toLowerCase()],
    );

    if (!mounted) return;

    setState(() {
      record = parent;
      loading = false;
    });
  }

  Future<void> fetchCaregiver() async {
    /*
     * The same get_caregivers.php is used by:
     *
     * Admin:
     * get_caregivers.php
     * Returns every caregiver.
     *
     * User:
     * get_caregivers.php?user_id=24
     * Returns only caregivers assigned to user 24's
     * Dad or Mom family records.
     */
    final Uri url = Uri.parse('${ApiConfig.baseUrl}/get_caregivers.php')
        .replace(
          queryParameters: <String, String>{
            'user_id': widget.userId.toString(),
          },
        );

    final http.Response response = await http
        .get(url)
        .timeout(const Duration(seconds: 15));

    if (response.body.trim().isEmpty) {
      throw Exception('get_caregivers.php returned an empty response.');
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid response from get_caregivers.php.');
    }

    if (decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Unable to load caregiver.',
      );
    }

    final List<Map<String, dynamic>> caregivers = convertList(
      decoded['caregivers'],
    );

    if (!mounted) return;

    setState(() {
      record = caregivers.isEmpty ? <String, dynamic>{} : caregivers.first;

      loading = false;
    });
  }

  String value(String key) {
    final String result = record[key]?.toString().trim() ?? '';

    return result.isEmpty ? '-' : result;
  }

  String caregiverImageUrl() {
    final String raw = record['image_url']?.toString().trim() ?? '';

    if (raw.isEmpty) {
      return '';
    }

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }

    final String normalized = raw.startsWith('/') ? raw.substring(1) : raw;

    return '${ApiConfig.baseUrl}/$normalized';
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text(
                  'Record',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 31,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 2,
                  child: IconButton(
                    tooltip: 'Back',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 21,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(width: double.infinity, height: 2.2, color: Colors.black),
        ],
      ),
    );
  }

  Widget caregiverPhoto() {
    final String url = caregiverImageUrl();

    return Container(
      width: 105,
      height: 105,
      decoration: BoxDecoration(
        color: mint,
        shape: BoxShape.circle,
        border: Border.all(color: darkMint, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty
          ? const Icon(Icons.person_rounded, size: 65, color: Colors.black54)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stackTrace) {
                    return const Icon(
                      Icons.person_rounded,
                      size: 65,
                      color: Colors.black54,
                    );
                  },
            ),
    );
  }

  Widget informationField({required String label, required String text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 15,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget details() {
    if (record.isEmpty) {
      return Center(
        child: Text(
          isCaregiver
              ? 'No caregiver is assigned to this family.'
              : 'No $pageTitle information is available.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 15,
            color: Colors.black54,
          ),
        ),
      );
    }

    return Column(
      children: [
        Text(
          pageTitle,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (isCaregiver) ...[
          const SizedBox(height: 15),
          caregiverPhoto(),
          const SizedBox(height: 18),
          informationField(label: 'Name', text: value('name')),
          informationField(
            label: 'Caregiver ID',
            text: value('caregiver_code'),
          ),
          informationField(
            label: 'Identification card no.',
            text: value('ic_number'),
          ),
          informationField(label: 'Speciality', text: value('speciality')),
          informationField(label: 'Languages', text: value('languages')),
          informationField(label: 'Status', text: value('status')),
        ] else ...[
          const SizedBox(height: 16),
          informationField(label: 'Name', text: value('name')),
          informationField(
            label: 'Identification card no.',
            text: value('ic_number'),
          ),
          informationField(label: 'Age', text: value('age')),
          informationField(label: 'Service', text: value('service')),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        child: Column(
          children: [
            header(),
            Expanded(
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(color: darkMint),
                    )
                  : errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 14),
                            FilledButton(
                              onPressed: fetchRecord,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: fetchRecord,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(25, 20, 25, 30),
                        children: [details()],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
