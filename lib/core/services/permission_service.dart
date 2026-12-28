import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

/// Runtime permission checks and requests.
abstract final class PermissionService {
  static Future<bool> hasSharedStorage() async {
    if (!Platform.isAndroid) return false;
    return await Permission.manageExternalStorage.isGranted ||
        await Permission.storage.isGranted;
  }

  /// Android 11+ uses "All files access"; older versions use the storage
  /// permission.
  static Future<bool> requestSharedStorage() async {
    if (!Platform.isAndroid) return false;
    if (await hasSharedStorage()) return true;
    if (await Permission.manageExternalStorage.request().isGranted) return true;
    return Permission.storage.request().isGranted;
  }
}
