import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Displays a tenant's compressed local profile photo or falls back to initials.
class TenantAvatar extends StatelessWidget {
  const TenantAvatar({
    super.key,
    required this.fullName,
    this.photoPath,
    this.radius = 24,
  });

  final String fullName;
  final String? photoPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final hasFile =
        photoPath != null && photoPath!.isNotEmpty && File(photoPath!).existsSync();
    if (hasFile) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(photoPath!)),
      );
    }

    final initial =
        fullName.trim().isNotEmpty ? fullName.trim()[0].toUpperCase() : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.75,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
