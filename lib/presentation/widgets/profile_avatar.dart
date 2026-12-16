import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// The profile picture, falling back to the member's initial when there is no
/// photo yet.
///
/// The photo arrives as base64 from the user document, so it is decoded once here
/// and every screen that shows an avatar uses this widget.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.name,
    super.key,
    this.photoBase64,
    this.radius = 22,
  });

  final String name;
  final String? photoBase64;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? photo = photoBase64;
    if (photo != null && photo.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: MemoryImage(base64Decode(photo)),
      );
    }
    final String initial = name.trim().isEmpty
        ? '?'
        : name.trim().substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primaryContainer,
      child: Text(
        initial,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
