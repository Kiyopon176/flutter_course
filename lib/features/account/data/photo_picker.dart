import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

import '../models/photo_result.dart';

/// Camera permission + image_picker + a copy into the documents directory.
///
/// Permission is requested here, at the tap — never at app start. Every
/// [PermissionStatus] is mapped; the screen decides what to say.
class PhotoPicker {
  PhotoPicker(this._directory, [ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final Directory _directory;
  final ImagePicker _picker;

  Future<PhotoResult> takePhoto() async {
    final status = await Permission.camera.request();
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        return _capture();
      case PermissionStatus.denied:
        return const PhotoDenied();
      case PermissionStatus.permanentlyDenied:
        return const PhotoPermanentlyDenied();
      case PermissionStatus.restricted:
        return const PhotoRestricted();
    }
  }

  Future<PhotoResult> _capture() async {
    final shot = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (shot == null) return const PhotoCancelled();
    // image_picker writes into the cache/temporary dir, which the OS may
    // clear: copy into documents, under a new name so Image.file reloads.
    final name = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(shot.path).copy(p.join(_directory.path, name));
    return PhotoTaken(name);
  }
}
