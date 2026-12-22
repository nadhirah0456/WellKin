import 'package:flutter/material.dart';

import 'disease_screen.dart';
import 'home_screen.dart';
import 'record_details_screen.dart';
import 'settings_screen.dart';

class RecordScreen extends StatelessWidget {
  final int userId;

  const RecordScreen({super.key, required this.userId});

  static const Color mint = Color(0xFFC8EEEA);

  Widget recordButton({
    required BuildContext context,
    required String title,
    required String recordType,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                RecordDetailsScreen(userId: userId, recordType: recordType),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget navItem({
    required String iconPath,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: active ? mint : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Image.asset(iconPath, fit: BoxFit.contain),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 8,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget bottomNavigation(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.black.withValues(alpha: 0.18)),
          ),
        ),
        child: Row(
          children: [
            navItem(
              iconPath: 'assets/homeIcon.png',
              label: 'Home',
              active: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => HomeScreen(userId: userId)),
                );
              },
            ),
            navItem(
              iconPath: 'assets/personIcon.png',
              label: 'Record',
              active: true,
              onTap: () {},
            ),
            navItem(
              iconPath: 'assets/diseaseIcon.png',
              label: 'Disease',
              active: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DiseaseScreen(userId: userId),
                  ),
                );
              },
            ),
            navItem(
              iconPath: 'assets/accessIcon.png',
              label: 'Access',
              active: false,
              onTap: () {},
            ),
            navItem(
              iconPath: 'assets/settingsIcon.png',
              label: 'Settings',
              active: false,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(userId: userId),
                  ),
                );
              },
            ),
          ],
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
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 15, 18, 0),
              child: Column(
                children: [
                  const SizedBox(
                    height: 50,
                    child: Center(
                      child: Text(
                        'Record',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 31,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 2.2,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(25, 27, 25, 28),
                children: [
                  recordButton(
                    context: context,
                    title: 'Dad',
                    recordType: 'dad',
                  ),
                  recordButton(
                    context: context,
                    title: 'Mom',
                    recordType: 'mom',
                  ),
                  recordButton(
                    context: context,
                    title: 'Caregiver',
                    recordType: 'caregiver',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigation(context),
    );
  }
}
