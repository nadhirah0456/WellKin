import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../widgets/admin_bottom_nav.dart';

class AdminGivenAccessScreen extends StatefulWidget {
  const AdminGivenAccessScreen({super.key});

  @override
  State<AdminGivenAccessScreen> createState() => _AdminGivenAccessScreenState();
}

class _AdminGivenAccessScreenState extends State<AdminGivenAccessScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color green = Color(0xFF70DC4D);
  static const Color red = Color(0xFFFF4D5B);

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

  Future<void> loadRequests() async {
    setState(() => loading = true);

    try {
      final http.Response response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/get_admin_given_access.php'),
      );

      if (response.body.trim().isEmpty) {
        throw Exception(
          'get_admin_given_access.php returned an empty response.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ??
                    'Unable to load access requests.'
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
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> updateRequest({
    required int requestId,
    required String action,
  }) async {
    try {
      final http.Response response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/update_given_access.php'),
        headers: const <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(<String, dynamic>{
          'request_id': requestId,
          'action': action,
        }),
      );

      if (response.body.trim().isEmpty) {
        throw Exception('update_given_access.php returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ??
                    'Unable to update access request.'
              : 'Invalid server response.',
        );
      }

      await loadRequests();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decoded['message']?.toString() ?? 'Updated successfully.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 16, 0),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 58,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                const Text(
                  'Given\nAccess',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 29,
                    height: 0.90,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 5,
                  child: IconButton(
                    tooltip: 'Back',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 21,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(width: double.infinity, height: 2, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildInformationBox({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              value,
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

  Widget buildRequestCard(Map<String, dynamic> request, int index) {
    final int requestId = int.tryParse(request['id']?.toString() ?? '0') ?? 0;

    final String status = request['status']?.toString() ?? 'pending';

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        children: <Widget>[
          Text(
            'User ${index + 1}',
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          buildInformationBox(
            label: 'Relationship',
            value: request['relationship']?.toString() ?? '-',
          ),
          buildInformationBox(
            label: 'Identification card no.',
            value: request['ic_number']?.toString() ?? '-',
          ),
          const SizedBox(height: 10),
          if (status == 'pending')
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 100,
                  height: 41,
                  child: FilledButton(
                    onPressed: () =>
                        updateRequest(requestId: requestId, action: 'approve'),
                    style: FilledButton.styleFrom(backgroundColor: green),
                    child: const Text(
                      'Approve',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 100,
                  height: 41,
                  child: FilledButton(
                    onPressed: () =>
                        updateRequest(requestId: requestId, action: 'delete'),
                    style: FilledButton.styleFrom(backgroundColor: red),
                    child: const Text(
                      'Delete',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: status == 'approved'
                        ? Colors.green
                        : Colors.redAccent,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () =>
                      updateRequest(requestId: requestId, action: 'delete'),
                  icon: const Icon(Icons.delete_rounded, color: red),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                        padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
                        children: requests.isEmpty
                            ? const <Widget>[
                                SizedBox(height: 120),
                                Text(
                                  'No access requests.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 15,
                                  ),
                                ),
                              ]
                            : List<Widget>.generate(
                                requests.length,
                                (int index) =>
                                    buildRequestCard(requests[index], index),
                              ),
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(currentIndex: 5),
    );
  }
}
