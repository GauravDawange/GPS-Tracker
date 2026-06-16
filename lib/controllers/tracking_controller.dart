import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:get/get.dart';

import '../models/location_model.dart';
import '../services/battery_service.dart';
import '../services/storage_service.dart';
import '../utils/permissions.dart';

class TrackingController extends GetxController {
  final isTracking = false.obs;
  final locations = <LocationModel>[].obs;
  final batteryLevel = (-1).obs;
  final statusMessage = ''.obs;

  Timer? _batteryTimer;
  StreamSubscription? _locationSub;

  @override
  void onInit() {
    super.onInit();
    _loadStoredLocations();
    _startBatteryPolling();
    _checkIfAlreadyRunning();
  }

  void _loadStoredLocations() {
    locations.assignAll(StorageService.getAllLocations());
  }

  void _startBatteryPolling() {
    _fetchBattery();
    _batteryTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _fetchBattery());
  }

  Future<void> _fetchBattery() async {
    batteryLevel.value = await BatteryService.getBatteryLevel();
  }

  Future<void> _checkIfAlreadyRunning() async {
    final running = await FlutterBackgroundService().isRunning();
    if (running) {
      isTracking.value = true;
      _subscribeToLocationUpdates();
    }
  }

  Future<void> startTracking() async {
    final granted = await PermissionsHelper.requestLocationPermissions();
    if (!granted) {
      statusMessage.value = 'Location permission is required to start tracking.';
      Get.snackbar(
        'Permission Required',
        'Please allow "Always" location access in device settings.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        mainButton: TextButton(
          onPressed: PermissionsHelper.openSettings,
          child: const Text('Open Settings',
              style: TextStyle(color: Colors.white)),
        ),
      );
      return;
    }

    await FlutterBackgroundService().startService();
    isTracking.value = true;
    statusMessage.value = '';
    _subscribeToLocationUpdates();
  }

  Future<void> stopTracking() async {
    FlutterBackgroundService().invoke('stopService');
    await Future.delayed(const Duration(milliseconds: 500));
    _locationSub?.cancel();
    _locationSub = null;
    isTracking.value = false;
  }

  Future<void> clearAllLocations() async {
    await StorageService.clearAll();
    locations.clear();
  }

  Future<void> refreshLocations() async {
    _loadStoredLocations();
  }

  void _subscribeToLocationUpdates() {
    _locationSub?.cancel();
    _locationSub =
        FlutterBackgroundService().on('locationUpdate').listen((event) {
      if (event == null) return;
      final loc = LocationModel.fromMap(event.cast<String, dynamic>());
      locations.insert(0, loc);
    });
  }

  @override
  void onClose() {
    _batteryTimer?.cancel();
    _locationSub?.cancel();
    super.onClose();
  }
}
