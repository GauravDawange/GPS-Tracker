# GPS Tracker

A Flutter application that continuously tracks and stores the device’s GPS location every 60 seconds, even when the app is in the background, minimized, screen locked, or removed from recent apps. The app also displays the current battery percentage on the home screen.

---

## Features

### Location Tracking

* Records device location every 60 seconds
* Stores:

  * Latitude
  * Longitude
  * Accuracy
  * Timestamp
* Works continuously during:

  * Background mode
  * App minimized
  * Screen locked
  * App removed from recent apps (Android)
* Stores all records locally for offline access

---

### Tracking Controls

* **START** button begins the tracking session
* **STOP** button stops tracking and saves the session
* Automatically reconnects to an active tracking session if the app is reopened

---

### Location History

* Displays all recorded locations in a scrollable list
* Shows newest records first
* Each record contains:

  * Coordinates
  * Accuracy indicator
  * Time of capture
* Includes option to clear all stored records

---

### Battery Display

* Shows live battery percentage on the home screen
* Updates automatically at regular intervals
* Uses native platform integration to fetch battery information

---

## Architecture

The project follows **MVVM (Model-View-ViewModel)** architecture.

### Why MVVM?

MVVM keeps the application clean by separating:

* **Model** → Handles data structure
* **View** → Handles UI only
* **ViewModel** → Handles business logic and state

This makes the project:

* Easy to maintain
* Easy to scale
* Easy to test
* Easy to explain in interviews

---

## Application Flow

### App Startup

1. Initialize local storage
2. Load previous location history
3. Fetch current battery percentage
4. Check if tracking is already active

---

### Start Tracking Flow

1. User taps START
2. App asks for required permissions
3. Tracking service starts
4. Foreground notification appears
5. Location recording begins every 60 seconds
6. Each location is stored locally
7. UI updates automatically

---

### Background Tracking Flow

Tracking continues even if:

* User minimizes the app
* User locks the device
* User switches to another app
* User removes the app from recent apps

This ensures uninterrupted location collection.

---

### Stop Tracking Flow

1. User taps STOP
2. Tracking service stops
3. Notification is removed
4. UI updates to inactive state

---

## Local Storage

All location data is stored locally.

Stored information:

* Latitude
* Longitude
* Accuracy
* Timestamp

Benefits:

* Works without internet
* Fast data access
* Data remains available after app restart

---

## Battery Integration

Battery percentage is fetched using native platform communication.

Flow:

Flutter UI
↓
Native code
↓
Get battery percentage
↓
Return to Flutter
↓
Display on screen

This ensures accurate battery data directly from the device.

---

## Permission Handling

Required permissions:

* Location access
* Background location access
* Foreground service permission
* Notification permission

Permission flow:

1. Ask for location permission
2. Ask for background permission
3. Start tracking only after approval

This ensures the app can continue working outside the foreground.

---

## Testing Flow

### Battery Test

Open app → verify battery percentage appears.

---

### Start Test

Tap START → allow permissions → verify tracking becomes active.

---

### First Location Test

Wait a few seconds → verify first location record appears.

---

### Background Test

Minimize app → wait 60 seconds → reopen → verify new record.

---

### Screen Lock Test

Lock screen → wait 60 seconds → unlock → verify new record.

---

### Force Kill Test

Remove app from recent apps → wait 60 seconds → reopen → verify records were still added.

---

### Stop Test

Tap STOP → verify tracking stops.

---

### Clear History Test

Tap Clear All → verify list becomes empty.

---

## Key Concepts Used

* Background execution
* Foreground services
* Periodic location tracking
* Local data persistence
* Native platform communication
* Permission management
* State management
* MVVM architecture

---

## Conclusion

This application demonstrates real-world implementation of:

* Continuous background location tracking
* Battery monitoring
* Persistent local storage
* Clean architecture
* Proper lifecycle handling

It focuses on reliability, offline support, and maintaining tracking even under challenging conditions like app minimization or force removal.
