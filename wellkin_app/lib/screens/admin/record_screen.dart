import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../widgets/admin_bottom_nav.dart';
import 'record_management_screen.dart';

class AdminRecordScreen extends StatefulWidget {
  const AdminRecordScreen({super.key});

  @override
  State<AdminRecordScreen> createState() {
    return _AdminRecordScreenState();
  }
}

class _AdminRecordScreenState extends State<AdminRecordScreen> {
  static const Color mintColor = Color(0xFFC8EEEA);
  static const Color darkMintColor = Color(0xFF49C8C1);
  static const Color redColor = Color(0xFFFF4D59);

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();

    fetchUsers();
  }

  Future<void> fetchUsers() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final Uri url = Uri.parse(
        'http://10.0.2.2/wellkin_api/get_admin_records.php',
      );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      debugPrint('Admin records response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Server returned status ${response.statusCode}.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response from PHP.');
      }

      if (decoded['success'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load users.',
        );
      }

      final dynamic rawUsers = decoded['users'];

      final List<Map<String, dynamic>> loadedUsers = rawUsers is List
          ? rawUsers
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
        users = loadedUsers;
        isLoading = false;
      });
    } catch (error) {
      debugPrint('Fetch users error: $error');

      if (!mounted) return;

      setState(() {
        isLoading = false;

        errorMessage =
            'Cannot load registered users.\n\n'
            'Please check:\n'
            '• WAMP is green\n'
            '• get_admin_records.php exists\n'
            '• ApiConfig.baseUrl is correct\n\n'
            '$error';
      });
    }
  }

  int getUserId(Map<String, dynamic> user) {
    return int.tryParse(user['id']?.toString() ?? '') ?? -1;
  }

  String getUserName(Map<String, dynamic> user) {
    final String name = user['name']?.toString().trim() ?? '';

    if (name.isEmpty) {
      return 'Unnamed User';
    }

    return name;
  }

  Future<void> openUserRecord(Map<String, dynamic> user) async {
    final int userId = getUserId(user);

    if (userId <= 0) {
      return;
    }

    final bool? changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => RecordManagementScreen(userId: userId)),
    );

    if (changed == true) {
      await fetchUsers();
    }
  }

  Future<void> openAddRecord() async {
    final bool? changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const RecordManagementScreen()),
    );

    if (changed == true) {
      await fetchUsers();
    }
  }

  Future<void> deleteUser(Map<String, dynamic> user) async {
    final int userId = getUserId(user);
    final String userName = getUserName(user);

    if (userId <= 0) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Account',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Are you sure you want to delete '
            '$userName?\n\n'
            'The user account and all related '
            'family records, diseases, medication, '
            'appointments and access records will '
            'also be deleted.',
            style: const TextStyle(fontFamily: 'Fredoka'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      final http.Response response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/delete_admin_user.php'),
        body: {'user_id': userId.toString()},
      );

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Delete failed.'
              : 'Invalid response.',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$userName was deleted.'),
          backgroundColor: Colors.green,
        ),
      );

      await fetchUsers();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Center(
                child: Text(
                  'Record',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 29,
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
                    Navigator.maybePop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Container(width: double.infinity, height: 2.2, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildUserTile(Map<String, dynamic> user) {
    final String userName = getUserName(user);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: mintColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            openUserRecord(user);
          },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 5, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete account',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    deleteUser(user);
                  },
                  icon: const CircleAvatar(
                    radius: 10,
                    backgroundColor: redColor,
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 47,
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
                onPressed: fetchUsers,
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: const [
        SizedBox(height: 100),
        Icon(Icons.people_outline_rounded, size: 53, color: Colors.black38),
        SizedBox(height: 13),
        Text(
          'No registered users yet.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget buildRecordList() {
    return Expanded(
      child: Stack(
        children: [
          RefreshIndicator(
            color: darkMintColor,
            onRefresh: fetchUsers,
            child: users.isEmpty
                ? buildEmptyState()
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(15, 11, 15, 78),
                    itemCount: users.length,
                    itemBuilder: (BuildContext context, int index) {
                      return buildUserTile(users[index]);
                    },
                  ),
          ),
          Positioned(
            right: 13,
            bottom: 11,
            child: FloatingActionButton.small(
              heroTag: 'admin_record_add_button',
              backgroundColor: darkMintColor,
              foregroundColor: Colors.white,
              elevation: 2,
              onPressed: openAddRecord,
              child: const Icon(Icons.add_rounded, size: 27),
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
        bottom: false,
        child: Column(
          children: [
            buildHeader(),
            if (isLoading)
              buildLoading()
            else if (errorMessage != null)
              buildError()
            else
              buildRecordList(),
          ],
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(currentIndex: 1),
    );
  }
}
