import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

/// Centralized permission handling service
class PermissionService {
  static PermissionService? _instance;
  static PermissionService get instance => _instance ??= PermissionService._();
  PermissionService._();

  /// Request storage permission (handles Android 11+ scoped storage)
  Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;

    // Try MANAGE_EXTERNAL_STORAGE first (Android 11+)
    var status = await Permission.manageExternalStorage.status;
    if (status.isGranted) return true;

    status = await Permission.manageExternalStorage.request();
    if (status.isGranted) return true;

    // Fallback to regular storage permission
    status = await Permission.storage.request();
    return status.isGranted;
  }

  /// Request camera permission
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Check if storage permission is granted
  Future<bool> get hasStoragePermission async {
    if (!Platform.isAndroid) return true;
    final manage = await Permission.manageExternalStorage.isGranted;
    if (manage) return true;
    return await Permission.storage.isGranted;
  }

  /// Check if camera permission is granted
  Future<bool> get hasCameraPermission async {
    return await Permission.camera.isGranted;
  }

  /// Open app settings for the user to manually grant permissions
  Future<void> openSettings() async {
    await openAppSettings();
  }
}
