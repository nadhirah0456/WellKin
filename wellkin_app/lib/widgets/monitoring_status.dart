import 'package:flutter/material.dart';

bool isActivityCompleted(Map<String, dynamic> item) {
  final dynamic raw = item['is_completed'];

  if (raw is bool) {
    return raw;
  }

  final String rawText = raw?.toString().trim().toLowerCase() ?? '';

  final String status =
      item['caregiver_status']?.toString().trim().toLowerCase() ?? '';

  return rawText == '1' || rawText == 'true' || status == 'completed';
}

class MonitoringStatusIcon extends StatelessWidget {
  final Map<String, dynamic> item;

  const MonitoringStatusIcon({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final bool completed = isActivityCompleted(item);

    return CircleAvatar(
      radius: 11,
      backgroundColor: completed ? Colors.green : Colors.redAccent,
      child: Icon(
        completed ? Icons.check_rounded : Icons.close_rounded,
        size: 15,
        color: Colors.white,
      ),
    );
  }
}
