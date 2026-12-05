import 'package:flutter/material.dart';

import '../config.dart';

/// About dialog: photo, name and student ID (like the Name Card app).
void showAboutAppDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('About'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundImage: const AssetImage('assets/profile.png'),
          ),
          const SizedBox(height: 16),
          Text(studentName, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Student ID: $studentId'),
          const SizedBox(height: 12),
          Text(
            '$appName\nMobile App Design final project\nData: TheMealDB',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
