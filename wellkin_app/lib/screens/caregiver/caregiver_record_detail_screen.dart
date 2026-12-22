import 'package:flutter/material.dart';

class CaregiverRecordDetailScreen extends StatelessWidget {
  final int caregiverId;
  final String caregiverName;
  final int userId;
  final String accountOwnerName;
  final List<Map<String, dynamic>> familyMembers;

  const CaregiverRecordDetailScreen({
    super.key,
    required this.caregiverId,
    required this.caregiverName,
    required this.userId,
    required this.accountOwnerName,
    required this.familyMembers,
  });

  static const Color mint = Color(0xFFC8EEEA);

  String itemValue(
    Map<String, dynamic> item,
    String key, {
    String fallback = '-',
  }) {
    final String result = item[key]?.toString().trim() ?? '';

    return result.isEmpty ? fallback : result;
  }

  String possessiveName() {
    final String firstName = accountOwnerName.trim().split(' ').first;

    if (firstName.toLowerCase().endsWith('s')) {
      return "$firstName'";
    }

    return "$firstName's";
  }

  Widget buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 14, 16, 0),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                const Center(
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
                Positioned(
                  left: 0,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Container(width: double.infinity, height: 2.3, color: Colors.black),
        ],
      ),
    );
  }

  Widget readOnlyValue({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 34),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 12,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMember(Map<String, dynamic> member) {
    final String relationship = itemValue(
      member,
      'relationship',
      fallback: 'Family Member',
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Text(
              '${possessiveName()} $relationship',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 12),
          readOnlyValue(label: 'Name', value: itemValue(member, 'name')),
          readOnlyValue(
            label: 'Identification Card No.',
            value: itemValue(member, 'ic_number'),
          ),
          readOnlyValue(label: 'Age', value: itemValue(member, 'age')),
          readOnlyValue(label: 'Service', value: itemValue(member, 'service')),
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
            buildHeader(context),
            Expanded(
              child: familyMembers.isEmpty
                  ? const Center(
                      child: Text(
                        'No family information available.',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(25, 20, 25, 30),
                      children: familyMembers.map(buildMember).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
