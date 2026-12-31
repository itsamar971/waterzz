import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../config.dart';
import '../models/driver_booking.dart';

/// Shows the pickup point. Uses Google Maps when a Maps key is configured, otherwise a text placeholder.
class PickupMap extends StatelessWidget {
  const PickupMap({super.key, required this.booking});
  final DriverBooking booking;

  @override
  Widget build(BuildContext context) {
    final lat = booking.pickupLat, lng = booking.pickupLng;
    if (lat == null || lng == null) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('No map location for this address.')),
      );
    }
    if (isMock) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.blueGrey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Pickup: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}\n(map shows with Google Maps key)',
          textAlign: TextAlign.center,
        ),
      );
    }
    return SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(lat, lng),
            zoom: 15,
          ),
          markers: {
            Marker(
              markerId: MarkerId(booking.id),
              position: LatLng(lat, lng),
              infoWindow: InfoWindow(title: booking.pickupAddress),
            ),
          },
        ),
      ),
    );
  }
}
