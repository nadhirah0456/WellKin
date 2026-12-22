import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class GivenAccessScreen extends StatefulWidget {
  final int userId;
  final int familyRecordsId;

  const GivenAccessScreen({
    super.key,
    required this.userId,
    required this.familyRecordsId,
  });

  @override
  State<GivenAccessScreen> createState() => _GivenAccessScreenState();
}

class _GivenAccessScreenState extends State<GivenAccessScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color darkMint = Color(0xFF00897B);

  final TextEditingController relationshipController = TextEditingController();

  final TextEditingController icController = TextEditingController();

  bool saving = false;

  @override
  void dispose() {
    relationshipController.dispose();
    icController.dispose();
    super.dispose();
  }

  Future<void> submitRequest() async {
    final String relationship = relationshipController.text.trim();

    final String icNumber = icController.text.replaceAll(RegExp(r'\D'), '');

    if (relationship.isEmpty || icNumber.length != 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter the relationship and a 12-digit IC number.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final http.Response response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/save_given_access.php'),
        headers: const <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(<String, dynamic>{
          'owner_user_id': widget.userId,
          'family_records_id': widget.familyRecordsId,
          'relationship': relationship,
          'ic_number': icNumber,
        }),
      );

      if (response.body.trim().isEmpty) {
        throw Exception('save_given_access.php returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ??
                    'Unable to submit access request.'
              : 'Invalid server response.',
        );
      }

      relationshipController.clear();
      icController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decoded['message']?.toString() ?? 'Access request submitted.',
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
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 16, 0),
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
          const SizedBox(height: 4),
          Container(width: double.infinity, height: 2, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildInput({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 18,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: mint,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: darkMint, width: 1.5),
              ),
            ),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 38, 24, 30),
                child: Column(
                  children: <Widget>[
                    buildInput(
                      label: 'Relationship',
                      controller: relationshipController,
                    ),
                    buildInput(
                      label: 'Identification card no.',
                      controller: icController,
                      keyboardType: TextInputType.number,
                      maxLength: 12,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 125,
                      height: 45,
                      child: FilledButton(
                        onPressed: saving ? null : submitRequest,
                        style: FilledButton.styleFrom(
                          backgroundColor: darkMint,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: saving
                            ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Submit',
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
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
    );
  }
}
