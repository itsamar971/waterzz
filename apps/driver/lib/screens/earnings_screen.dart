import 'package:flutter/material.dart';
import '../models/driver_booking.dart';
import '../services/driver_service.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DriverService();
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: service.myTanker(),
        builder: (context, tankerSnap) {
          if (tankerSnap.hasError) return Center(child: Text('Could not load earnings: ${tankerSnap.error}'));
          if (!tankerSnap.hasData) return const Center(child: CircularProgressIndicator());
          final tanker = tankerSnap.data;
          if (tanker == null) return const Center(child: Text('No tanker assigned yet.'));
          // Live: recalculates whenever a booking changes.
          return StreamBuilder<List<DriverBooking>>(
            stream: service.watchBookings(tanker['id'] as String),
            builder: (context, snap) {
              if (snap.hasError) return Center(child: Text('Could not load earnings: ${snap.error}'));
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              final total = snap.data!.where((b) => b.status == 'delivered').fold<double>(0, (s, b) => s + b.amount);
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Total from delivered bookings'),
                  const SizedBox(height: 8),
                  Text('₹ ${total.toStringAsFixed(2)}', style: Theme.of(context).textTheme.displaySmall),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
