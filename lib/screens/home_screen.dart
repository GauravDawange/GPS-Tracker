import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/tracking_controller.dart';
import '../models/location_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TrackingController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: _buildAppBar(controller),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusCard(controller: controller),
          _ActionButton(controller: controller),
          _LocationsHeader(controller: controller),
          Expanded(child: _LocationsList(controller: controller)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(TrackingController controller) {
    return AppBar(
      backgroundColor: const Color(0xFF1565C0),
      elevation: 0,
      title: const Row(
        children: [
          Icon(Icons.location_on, color: Colors.white70, size: 22),
          SizedBox(width: 8),
          Text(
            'GPS Tracker',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
      actions: [
        _BatteryWidget(controller: controller),
        const SizedBox(width: 12),
      ],
    );
  }
}

class _BatteryWidget extends StatelessWidget {
  final TrackingController controller;
  const _BatteryWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final level = controller.batteryLevel.value;

      Color color;
      IconData icon;

      if (level < 0) {
        color = Colors.white54;
        icon = Icons.battery_unknown;
      } else if (level <= 20) {
        color = const Color(0xFFFF6B6B);
        icon = Icons.battery_1_bar;
      } else if (level <= 50) {
        color = const Color(0xFFFFD93D);
        icon = Icons.battery_3_bar;
      } else {
        color = const Color(0xFF6BCB77);
        icon = Icons.battery_full;
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 4),
            Text(
              level < 0 ? 'N/A' : '$level%',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    });
  }
}


class _StatusCard extends StatelessWidget {
  final TrackingController controller;
  const _StatusCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tracking = controller.isTracking.value;
      final count = controller.locations.length;

      return Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(
              color:
                  tracking ? const Color(0xFF43A047) : const Color(0xFFBDBDBD),
              width: 4,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              _AnimatedDot(isActive: tracking),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tracking ? 'Tracking Active' : 'Tracking Paused',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: tracking
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFF616161),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tracking
                          ? 'Recording every 60 seconds'
                          : 'Tap "Start Tracking" to begin',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1565C0),
                      ),
                    ),
                    const Text(
                      'pts',
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF1976D2),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}


class _AnimatedDot extends StatefulWidget {
  final bool isActive;
  const _AnimatedDot({required this.isActive});

  @override
  State<_AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<_AnimatedDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      return Container(
        width: 14,
        height: 14,
        decoration: const BoxDecoration(
          color: Color(0xFFBDBDBD),
          shape: BoxShape.circle,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _scale,
      builder: (_, __) => Transform.scale(
        scale: _scale.value,
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: const Color(0xFF43A047),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF43A047).withValues(alpha: 0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _ActionButton extends StatelessWidget {
  final TrackingController controller;
  const _ActionButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tracking = controller.isTracking.value;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed:
                tracking ? controller.stopTracking : controller.startTracking,
            icon: Icon(
              tracking ? Icons.stop_rounded : Icons.play_arrow_rounded,
              size: 24,
            ),
            label: Text(
              tracking ? 'STOP TRACKING' : 'START TRACKING',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  tracking ? const Color(0xFFE53935) : const Color(0xFF1976D2),
              foregroundColor: Colors.white,
              elevation: 2,
              shadowColor: tracking
                  ? const Color(0xFFE53935).withValues(alpha: 0.4)
                  : const Color(0xFF1976D2).withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      );
    });
  }
}


class _LocationsHeader extends StatelessWidget {
  final TrackingController controller;
  const _LocationsHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.locations.length;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 4),
        child: Row(
          children: [
            const Icon(Icons.history_rounded,
                size: 18, color: Color(0xFF757575)),
            const SizedBox(width: 6),
            Text(
              'Recorded Locations ($count)',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF757575),
                letterSpacing: 0.2,
              ),
            ),
            const Spacer(),
            if (count > 0)
              TextButton(
                onPressed: () => _confirmClear(context, controller),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFE53935),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                child: const Text(
                  'Clear All',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      );
    });
  }

  void _confirmClear(BuildContext context, TrackingController controller) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear all locations?'),
        content: const Text(
            'This will permanently delete all recorded location history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.clearAllLocations();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}


class _LocationsList extends StatelessWidget {
  final TrackingController controller;
  const _LocationsList({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.locations;
      final tracking = controller.isTracking.value;

      if (list.isEmpty) {
        return _EmptyState(isTracking: tracking);
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: list.length,
        itemBuilder: (ctx, i) => _LocationCard(
          location: list[i],
          index: list.length - i,
        ),
      );
    });
  }
}


class _LocationCard extends StatelessWidget {
  final LocationModel location;
  final int index;

  const _LocationCard({required this.location, required this.index});

  @override
  Widget build(BuildContext context) {
    final accuracyColor = _accuracyColor(location.accuracy);
    final accuracyLabel = '±${location.accuracy.toStringAsFixed(0)} m';
    final formattedTime =
        DateFormat('MMM d, y  •  HH:mm:ss').format(location.timestamp);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: accuracyColor, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#$index',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accuracyColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: accuracyColor.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.gps_fixed,
                          size: 11, color: accuracyColor),
                      const SizedBox(width: 3),
                      Text(
                        accuracyLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accuracyColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.place_outlined,
                    size: 15, color: Color(0xFF9E9E9E)),
                const SizedBox(width: 5),
                Text(
                  '${location.latitude.toStringAsFixed(6)},  '
                  '${location.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF212121),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 13, color: Color(0xFFBDBDBD)),
                const SizedBox(width: 5),
                Text(
                  formattedTime,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _accuracyColor(double accuracy) {
    if (accuracy <= 10) return const Color(0xFF43A047);
    if (accuracy <= 50) return const Color(0xFFFB8C00);
    return const Color(0xFFE53935);
  }
}


class _EmptyState extends StatelessWidget {
  final bool isTracking;
  const _EmptyState({required this.isTracking});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                isTracking
                    ? Icons.location_searching_rounded
                    : Icons.map_outlined,
                size: 56,
                color: const Color(0xFFBDBDBD),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isTracking ? 'Waiting for first fix...' : 'No locations yet',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF757575),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isTracking
                  ? 'Your first GPS fix will appear here shortly.'
                  : 'Press "Start Tracking" to begin recording your route.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFFBDBDBD),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
