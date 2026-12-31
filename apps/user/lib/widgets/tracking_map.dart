import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../config.dart';
import '../models/tanker.dart';

/// Live tanker position. Uses Google Maps when a Maps key is configured, otherwise a text placeholder.
class TrackingMap extends StatelessWidget {
  const TrackingMap({super.key, required this.tanker});
  final Tanker tanker;

  @override
  Widget build(BuildContext context) {
    final lat = tanker.lat, lng = tanker.lng;
    if (lat == null || lng == null) {
      return const SizedBox(height: 220, child: Center(child: Text('Driver location not shared yet.')));
    }
    if (isMock) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Colors.blueGrey.shade50, borderRadius: BorderRadius.circular(12)),
        child: Text('${tanker.name} is at ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}\n(map shows with Google Maps key)', textAlign: TextAlign.center),
      );
    }
    return SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(target: LatLng(lat, lng), zoom: 14),
          markers: {Marker(markerId: MarkerId(tanker.id), position: LatLng(lat, lng), infoWindow: InfoWindow(title: tanker.name))},
        ),
      ),
    );
  }
}
