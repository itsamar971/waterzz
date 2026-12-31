import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../services/booking_service.dart';
import 'tracking_screen.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = BookingService();
    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: StreamBuilder<List<Booking>>(
        stream: service.watchMine(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Could not load bookings: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('No bookings yet.'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final b = items[i];
              return Card(
                child: ListTile(
                  key: Key('booking-${b.id}'),
                  title: Text(b.pickupAddress),
                  subtitle: Text('${b.litres} L • ₹${b.amount.toStringAsFixed(2)}\n${b.scheduledAt}\nStatus: ${b.status.replaceAll('_', ' ')}'),
                  isThreeLine: true,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TrackingScreen(bookingId: b.id))),
                  trailing: b.canCancel
                      ? TextButton(onPressed: () => service.cancel(b.id), child: const Text('Cancel'))
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
