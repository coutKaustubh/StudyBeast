import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants.dart';

/// Runtime permission helpers (Android 13+ notifications, camera, photos).
abstract final class AppPermissions {
  static Future<bool> ensureCamera(BuildContext context) async {
    final s = await Permission.camera.request();
    if (s.isGranted) return true;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.permissionCameraDenied)));
    }
    return false;
  }

  static Future<bool> ensurePhotos(BuildContext context) async {
    final photos = await Permission.photos.request();
    if (photos.isGranted) return true;
    final storage = await Permission.storage.request();
    if (storage.isGranted) return true;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.permissionPhotosDenied)));
    }
    return false;
  }

  static Future<bool> ensureNotifications(BuildContext context) async {
    final s = await Permission.notification.request();
    if (s.isGranted) return true;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.permissionNotifyDenied)));
    }
    return false;
  }
}
