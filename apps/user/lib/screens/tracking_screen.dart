import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../models/tanker.dart';
import '../services/booking_service.dart';
import '../services/tanker_service.dart';
import '../widgets/tracking_map.dart';

const _steps = ['pending', 'accepted', 'on_the_way', 'arrived', 'delivered'];

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track delivery')),
      body: StreamBuilder<Booking?>(
        stream: BookingService().watchOne(bookingId),
        builder: (context, bookingSnap) {
          final booking = bookingSnap.data;
          if (booking == null) return const Center(child: CircularProgressIndicator());
          return StreamBuilder<Tanker?>(
            stream: TankerService().watchOne(booking.tankerId),
            builder: (context, tankerSnap) {
              final tanker = tankerSnap.data;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(booking.pickupAddress, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('${booking.litres} L • ₹${booking.amount.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),
                  _StatusSteps(status: booking.status),
                  const SizedBox(height: 16),
                  if (tanker != null) TrackingMap(tanker: tanker) else const SizedBox(height: 220, child: Center(child: CircularProgressIndicator())),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _StatusSteps extends StatelessWidget {
  const _StatusSteps({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final current = _steps.indexOf(status);
    final cancelled = status == 'cancelled' || status == 'rejected';
    if (cancelled) {
      return Text('Booking $status', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold));
    }
    return Column(
      children: [
        for (var i = 0; i < _steps.length; i++)
          ListTile(
            dense: true,
            leading: Icon(i <= current ? Icons.check_circle : Icons.radio_button_unchecked,
                color: i <= current ? Colors.green : Colors.grey),
            title: Text(_steps[i].replaceAll('_', ' ')),
          ),
      ],
    );
  }
}
