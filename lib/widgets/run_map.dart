import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RunMap extends StatelessWidget {
  const RunMap({super.key, required this.points, this.controller});

  final List<LatLng> points;
  final MapController? controller;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: points.isEmpty ? const LatLng(-6.2, 106.8) : points.last,
        initialZoom: 16,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.flutterfirebase',
        ),
        if (points.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(points: points, strokeWidth: 5, color: Colors.blue),
            ],
          ),
        if (points.isNotEmpty)
          MarkerLayer(
            markers: [
              Marker(
                point: points.last,
                child: const Icon(Icons.my_location, color: Colors.red),
              ),
            ],
          ),
        const SimpleAttributionWidget(source: Text('OpenStreetMap')),
      ],
    );
  }
}

String runSummary(int meters, int seconds) {
  final m = (seconds ~/ 60).toString().padLeft(2, '0');
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '${(meters / 1000).toStringAsFixed(2)} km  •  $m:$s';
}
