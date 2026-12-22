import 'package:flutter/material.dart';

import '../screens/admin/admin_home_screen.dart';
import '../screens/admin/caregiver_details_screen.dart';
import '../screens/admin/caregiver_management_screen.dart';
import '../screens/admin/disease_management_screen.dart';
import '../screens/admin/given_access_screen.dart';
import '../screens/admin/record_screen.dart';

class AdminBottomNav extends StatelessWidget {
  final int currentIndex;

  const AdminBottomNav({super.key, required this.currentIndex});

  static const Color activeBackground = Color(0xFFC8EEEA);

  Future<void> _openPage(BuildContext context, int selectedIndex) async {
    // Do nothing when the selected page is already open.
    if (selectedIndex == currentIndex) {
      return;
    }

    late final Widget destination;

    switch (selectedIndex) {
      case 0:
        destination = const AdminHomeScreen();
        break;

      case 1:
        destination = const AdminRecordScreen();
        break;

      case 2:
        destination = const DiseaseManagementScreen();
        break;

      case 3:
        destination = const CaregiverDetailsScreen();
        break;

      case 4:
        destination = const CaregiverManagementScreen();
        break;

      case 5:
        destination = const AdminGivenAccessScreen();
        break;

      default:
        destination = const AdminHomeScreen();
    }

    await Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => destination));
  }

  Widget _buildItem({
    required BuildContext context,
    required int index,
    required String imagePath,
    required String label,
  }) {
    final bool isActive = currentIndex == index;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _openPage(context, index);
          },
          splashColor: activeBackground.withValues(alpha: 0.65),
          highlightColor: activeBackground.withValues(alpha: 0.30),
          child: SizedBox(
            height: 70,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 36,
                  height: 36,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isActive ? activeBackground : Colors.transparent,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          debugPrint(
                            'Cannot load navigation image: '
                            '$imagePath\n$error',
                          );

                          return const Icon(
                            Icons.image_not_supported_outlined,
                            size: 22,
                            color: Colors.black,
                          );
                        },
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 9,
                    height: 1,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.black.withValues(alpha: 0.20),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              offset: const Offset(0, -2),
              blurRadius: 5,
            ),
          ],
        ),
        child: Row(
          children: [
            _buildItem(
              context: context,
              index: 0,
              imagePath: 'assets/homeIcon.png',
              label: 'Home',
            ),
            _buildItem(
              context: context,
              index: 1,
              imagePath: 'assets/personIcon.png',
              label: 'Record',
            ),
            _buildItem(
              context: context,
              index: 2,
              imagePath: 'assets/diseaseIcon.png',
              label: 'Disease',
            ),
            _buildItem(
              context: context,
              index: 3,
              imagePath: 'assets/caregiverIcon.png',
              label: 'Caregiver',
            ),
            _buildItem(
              context: context,
              index: 4,
              imagePath: 'assets/manageIcon.png',
              label: 'Manage',
            ),
            _buildItem(
              context: context,
              index: 5,
              imagePath: 'assets/accessIcon.png',
              label: 'Access',
            ),
          ],
        ),
      ),
    );
  }
}
