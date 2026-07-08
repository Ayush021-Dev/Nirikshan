import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/geo_utils.dart';

/// Renders the officer's recent trail (from location_updates) as a
/// polyline, plus a marker at the current position. Pure display widget —
/// data comes in from the tracking screen.
class TrailPolyline extends StatelessWidget {
  const TrailPolyline({
    super.key,
    required this.trail,
    this.currentLat,
    this.currentLng,
  });

  final List<GeoPoint> trail;
  final double? currentLat;
  final double? currentLng;

  @override
  Widget build(BuildContext context) {
    final points = trail.map((p) => ll.LatLng(p.latitude, p.longitude)).toList();
    final center = currentLat != null && currentLng != null
        ? ll.LatLng(currentLat!, currentLng!)
        : (points.isNotEmpty ? points.last : const ll.LatLng(13.0827, 80.2707));

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: FlutterMap(
        options: MapOptions(initialCenter: center, initialZoom: 16),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.nirikshan.app',
          ),
          if (points.length > 1)
            PolylineLayer(
              polylines: [
                Polyline(points: points, strokeWidth: 4, color: AppColors.primary),
              ],
            ),
          if (currentLat != null && currentLng != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: ll.LatLng(currentLat!, currentLng!),
                  width: 24,
                  height: 24,
                  child: const Icon(Icons.my_location, color: AppColors.statusEmergency),
                ),
              ],
            ),
        ],
      ),
    );
  }
}