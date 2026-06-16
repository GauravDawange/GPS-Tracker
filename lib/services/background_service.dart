import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:path_provider/path_provider.dart';

import 'location_service.dart';
import 'storage_service.dart';

Future<void> initializeBackgroundService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: _onBackgroundServiceStart,
      isForegroundMode: true,
      autoStart: false,
      notificationChannelId: 'gps_tracker_channel',
      initialNotificationTitle: 'GPS Tracker',
      initialNotificationContent: 'Location tracking active',
      foregroundServiceNotificationId: 1001,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: _onBackgroundServiceStart,
      onBackground: _onIosBackground,
    ),
  );
}

@pragma('vm:entry-point')
Future<bool> _onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void _onBackgroundServiceStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  final appDocDir = await getApplicationDocumentsDirectory();
  await StorageService.init(hivePath: appDocDir.path);

  service.on('stopService').listen((_) {
    service.stopSelf();
  });

  await _captureAndNotify(service);

  Timer.periodic(const Duration(seconds: 60), (_) async {
    await _captureAndNotify(service);
  });
}

Future<void> _captureAndNotify(ServiceInstance service) async {
  final location = await LocationService.getCurrentLocation();
  if (location == null) return;

  await StorageService.saveLocation(location);
  service.invoke('locationUpdate', location.toMap());

  if (service is AndroidServiceInstance) {
    final h = location.timestamp.hour.toString().padLeft(2, '0');
    final m = location.timestamp.minute.toString().padLeft(2, '0');
    final s = location.timestamp.second.toString().padLeft(2, '0');
    service.setForegroundNotificationInfo(
      title: 'GPS Tracker — Recording',
      content:
          'Last fix at $h:$m:$s  •  '
          '${location.latitude.toStringAsFixed(5)}, '
          '${location.longitude.toStringAsFixed(5)}',
    );
  }
}
