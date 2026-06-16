# GPS Tracker

Flutter application that records device GPS location every 60 seconds and continues doing so even when backgrounded, minimized, screen locked, or force-killed. Battery percentage is shown live on the home screen using native platform channels.

---

## Features

**Location Tracking**
- Records latitude, longitude, accuracy, and timestamp on every fix
- 60-second interval maintained by a foreground service running in a separate Dart isolate
- Tracking survives: app backgrounded, screen locked, app minimized, and force-kill from recents (Android)
- All data persisted locally with Hive — no internet dependency

**Tracking Controls**
- START button requests permissions, launches the background service, and subscribes the UI to live location events
- STOP button sends a stop signal to the background isolate and dismisses the foreground notification
- On relaunch, the controller checks if the service is already running and reconnects automatically

**Location History**
- All recorded points displayed in a scrollable list, newest first
- Each card shows coordinates (6 decimal places), timestamp, and an accuracy badge (green ≤ 10 m, amber ≤ 50 m, red > 50 m)
- Clear All option with a confirmation dialog

**Battery Display**
- Battery percentage shown in the AppBar, updated every 30 seconds
- Implemented via a custom MethodChannel (`com.gpstracker/battery`) — no third-party package used
- Android: reads `ACTION_BATTERY_CHANGED` sticky broadcast in Kotlin
- iOS: reads `UIDevice.current.batteryLevel` in Swift

---

## Architecture — MVVM with GetX

The project follows MVVM. Views observe reactive state exposed by the controller; services handle all side effects.

```
lib/
├── models/
│   └── location_model.dart       data class + Hive TypeAdapter (hand-written, no codegen)
├── controllers/
│   └── tracking_controller.dart  GetxController — single source of truth for all UI state
├── services/
│   ├── background_service.dart   foreground service configuration + background isolate entry point
│   ├── location_service.dart     wraps Geolocator, returns LocationModel
│   ├── battery_service.dart      MethodChannel wrapper, returns int
│   └── storage_service.dart      Hive read/write, works in both main and background isolate
├── screens/
│   └── home_screen.dart          stateless UI, all state from Obx + TrackingController
└── utils/
    └── permissions.dart          two-step permission flow (foreground then background)
```

**Why GetX over Provider/BLoC:**
GetX reactive variables (`.obs`) rebuild only the widgets wrapped in `Obx()` that actually read them. No `BuildContext` threading required, and the controller lifecycle (`onInit` / `onClose`) replaces `initState` / `dispose` boilerplate cleanly.

**Why MVVM:**
The screen has zero business logic — it only reads `controller.isTracking`, `controller.locations`, `controller.batteryLevel` and calls `startTracking()` / `stopTracking()`. Everything else is in the controller or services, which makes the code testable and the responsibilities clear.

---

## Background Service — How It Works

`flutter_background_service` runs a separate Dart isolate with a foreground service on Android. Because isolates share no memory, every dependency is re-initialised inside the isolate from scratch.

**Startup flow:**
1. `main()` calls `initializeBackgroundService()` — this only configures the service, it does not start it
2. User taps START → `TrackingController.startTracking()` requests permissions, then calls `FlutterBackgroundService().startService()`
3. Android starts a foreground service with a persistent notification (channel: `gps_tracker_channel`)
4. The background isolate entry point runs: initialises Hive at the same path as the main isolate, starts a `Timer.periodic` of 60 seconds
5. Each tick: calls `Geolocator.getCurrentPosition()`, saves the result to Hive, and calls `service.invoke('locationUpdate', data)` to push the point to the main isolate
6. The main isolate's `TrackingController` listens on `FlutterBackgroundService().on('locationUpdate')` and inserts the new point at position 0 of the `locations` list — the UI rebuilds instantly via `Obx`

**Force-kill on Android:**
The foreground service keeps the process alive when the app is swiped from recents. Android only kills foreground services through Settings > Apps > Force Stop. `autoStart` is set to `false` intentionally — the service does not restart on its own after a cold boot, only while a tracking session is active.

**`@pragma('vm:entry-point')`:**
Both background isolate functions are annotated with this pragma. Without it, the AOT compiler removes them during tree-shaking in release builds and the service silently fails to start.

---

## Hive Storage

`LocationModel` has a hand-written `TypeAdapter` (typeId: 0) — no build_runner or code generation step needed. The adapter reads and writes four fields in fixed order: `double, double, double, int`.

`StorageService.init()` accepts an optional `hivePath`. The main isolate calls it without a path (hive_flutter resolves the directory automatically). The background isolate passes the path explicitly from `path_provider` to reach the same `.hive` file on disk.

Both isolates writing to the same file is safe because Hive handles concurrent access through file locks.

---

## Platform Channel — Battery

Channel name: `com.gpstracker/battery`  
Method: `getBatteryLevel` → returns `int`

**Android (Kotlin) — `MainActivity.kt`:**
```kotlin
val intent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
return intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
```
Sticky broadcasts don't require a registered receiver — passing `null` returns the last broadcast value immediately with no cleanup needed.

**iOS (Swift) — `AppDelegate.swift`:**
```swift
UIDevice.current.isBatteryMonitoringEnabled = true
result(Int(UIDevice.current.batteryLevel * 100))
```
The channel is registered in `application(_:didFinishLaunchingWithOptions:)` before `GeneratedPluginRegistrant.register()` so it's available from the first Dart call.

---

## Permissions

| Permission | Why |
|---|---|
| ACCESS_FINE_LOCATION | Precise GPS coordinates |
| ACCESS_BACKGROUND_LOCATION | Continue tracking when app is not in foreground (Android 10+) |
| FOREGROUND_SERVICE + FOREGROUND_SERVICE_LOCATION | Run a foreground service with location type |
| POST_NOTIFICATIONS | Show the tracking notification (Android 13+) |

The permission flow is two-step by Android's requirement: `locationWhenInUse` must be granted before `locationAlways` can be requested. Skipping this order causes Android to silently deny the background permission.

Minimum SDK is 29 because `ACCESS_BACKGROUND_LOCATION` was introduced in API 29.

---

## Running the Project

```bash
flutter pub get
flutter run
```

