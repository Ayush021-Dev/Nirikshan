import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;

import '../../../core/constants/app_colors.dart';
import '../../../models/deployment.dart';

/// Small map preview of the deployment's zone shape (circle or polygon)
/// plus the officer's current position marker, if known. Pin zones show
/// just a marker with no shape overlay.
class ZoneMapPreview extends StatelessWidget {
  const ZoneMapPreview({
    super.key,
    required this.deployment,
    this.officerLat,
    this.officerLng,
  });

  final Deployment deployment;
  final double? officerLat;
  final double? officerLng;

  ll.LatLng get _center {
    if (deployment.centerLat != null && deployment.centerLng != null) {
      return ll.LatLng(deployment.centerLat!, deployment.centerLng!);
    }
    if (deployment.polygonCoordinates.isNotEmpty) {
      final p = deployment.polygonCoordinates.first;
      return ll.LatLng(p.latitude, p.longitude);
    }
    if (officerLat != null && officerLng != null) {
      return ll.LatLng(officerLat!, officerLng!);
    }
    return const ll.LatLng(13.0827, 80.2707);
  }

  @override
  Widget build(BuildContext context) {
    final polygonPoints = deployment.polygonCoordinates
        .map((p) => ll.LatLng(p.latitude, p.longitude))
        .toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: FlutterMap(
        options: MapOptions(initialCenter: _center, initialZoom: 15),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.nirikshan.app',
          ),
          if (deployment.zoneType == ZoneType.circle &&
              deployment.centerLat != null &&
              deployment.centerLng != null &&
              deployment.radiusMeters != null)
            CircleLayer(
              circles: [
                CircleMarker(
                  point: ll.LatLng(deployment.centerLat!, deployment.centerLng!),
                  radius: deployment.radiusMeters!,
                  useRadiusInMeter: true,
                  color: AppColors.primary.withOpacity(0.15),
                  borderColor: AppColors.primary,
                  borderStrokeWidth: 2,
                ),
              ],
            ),
          if (deployment.zoneType == ZoneType.polygon && polygonPoints.length >= 3)
            PolygonLayer(
              polygons: [
                Polygon(
                  points: polygonPoints,
                  color: AppColors.primary.withOpacity(0.15),
                  borderColor: AppColors.primary,
                  borderStrokeWidth: 2,
                ),
              ],
            ),
          MarkerLayer(
            markers: [
              if (deployment.centerLat != null && deployment.zoneType == ZoneType.circle)
                Marker(
                  point: ll.LatLng(deployment.centerLat!, deployment.centerLng!),
                  width: 20,
                  height: 20,
                  child: const Icon(Icons.location_pin, color: AppColors.primary),
                ),
              if (officerLat != null && officerLng != null)
                Marker(
                  point: ll.LatLng(officerLat!, officerLng!),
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