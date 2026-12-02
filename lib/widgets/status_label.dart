import 'package:flutter/material.dart';

import '../logic/rules.dart';

/// The colored status label: Expired (red), Soon (orange), OK (green).
class StatusLabel extends StatelessWidget {
  final Status status;

  const StatusLabel({super.key, required this.status});

  Color get color {
    switch (status) {
      case Status.expired:
        return Colors.red;
      case Status.soon:
        return Colors.orange;
      case Status.ok:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusLabel(status),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
