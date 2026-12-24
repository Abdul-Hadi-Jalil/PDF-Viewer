import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum StorageAccess {
  /// The app can read every folder.
  granted,

  /// The user has not given access (yet).
  denied,

  /// Folder scanning is not available on this platform (iOS, web, desktop).
  unsupported,
}

/// Checks and requests access to the phone's shared storage.
///
/// Android 11+ needs "All files access" (MANAGE_EXTERNAL_STORAGE). Older
/// versions use READ_EXTERNAL_STORAGE; there `manageExternalStorage` reports
/// `restricted`.
class StoragePermissionService {
  const StoragePermissionService();

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  Future<StorageAccess> check() async {
    if (!isSupported) return StorageAccess.unsupported;
    try {
      if (await Permission.manageExternalStorage.isGranted ||
          await Permission.storage.isGranted) {
        return StorageAccess.granted;
      }
      return StorageAccess.denied;
    } on Exception {
      return StorageAccess.unsupported;
    }
  }

  /// Asks for access. On Android 11+ this opens a system settings page.
  Future<StorageAccess> request() async {
    if (!isSupported) return StorageAccess.unsupported;
    try {
      final manage = await Permission.manageExternalStorage.status;
      final status = manage.isRestricted
          ? await Permission.storage.request()
          : await Permission.manageExternalStorage.request();
      if (status.isPermanentlyDenied && manage.isRestricted) {
        await openAppSettings();
      }
      return await check();
    } on Exception {
      return StorageAccess.unsupported;
    }
  }
}
