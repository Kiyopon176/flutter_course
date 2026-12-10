import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../data/photo_picker.dart';
import '../models/photo_result.dart';
import '../state/auth_model.dart';
import '../state/settings_model.dart';

/// Avatar, name, and the camera permission flow (R31): asked at the tap,
/// every outcome handled, permanently denied → our dialog → system settings.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  Future<void> _takePhoto(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await context.read<PhotoPicker>().takePhoto();
    if (!context.mounted) return;
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    switch (result) {
      case PhotoTaken(:final fileName):
        await settings.setPhoto(fileName);
      case PhotoCancelled():
        break; // The user changed their mind; nothing to say.
      case PhotoDenied():
        say('Camera access is needed to take a profile photo.');
      case PhotoRestricted():
        say('The camera is restricted on this device.');
      case PhotoPermanentlyDenied():
        final go = await confirm(
          context,
          title: 'Camera is turned off',
          message:
              'Allow camera access for Shelf Life in the system settings '
              'to take a profile photo.',
          yes: 'Open settings',
        );
        if (go) await openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.select<SettingsModel, String?>((s) => s.photoPath);
    final account = context.select<AuthModel, String>(
      (a) => a.account?.displayName ?? 'Guest',
    );
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundImage: photo == null ? null : FileImage(File(photo)),
          child: photo == null ? const Icon(Icons.person, size: 48) : null,
        ),
        const SizedBox(height: 8),
        Text(account, style: Theme.of(context).textTheme.titleMedium),
        TextButton.icon(
          onPressed: () => _takePhoto(context),
          icon: const Icon(Icons.photo_camera),
          label: Text(photo == null ? 'Take a photo' : 'Retake photo'),
        ),
      ],
    );
  }
}
