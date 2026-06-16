import 'package:permission_handler/permission_handler.dart';

class PermissionsHelper {
  static Future<bool> requestLocationPermissions() async {
    await Permission.notification.request();

    final fgStatus = await Permission.locationWhenInUse.request();
    if (!fgStatus.isGranted) return false;

    final bgStatus = await Permission.locationAlways.request();
    if (!bgStatus.isGranted) return false;

    return true;
  }

  static Future<bool> arePermissionsGranted() async {
    final fg = await Permission.locationWhenInUse.isGranted;
    final bg = await Permission.locationAlways.isGranted;
    return fg && bg;
  }

  static Future<void> openSettings() => openAppSettings();
}
