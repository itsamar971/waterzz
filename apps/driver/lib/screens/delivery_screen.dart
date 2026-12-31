import 'package:flutter/material.dart';
import '../models/driver_booking.dart';
import '../services/driver_service.dart';
import '../widgets/pickup_map.dart';

class DeliveryScreen extends StatelessWidget {
  const DeliveryScreen({super.key, required this.booking});
  final DriverBooking booking;

  @override
  Widget build(BuildContext context) {
    final service = DriverService();
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery')),
      body: StreamBuilder<DriverBooking?>(
        stream: service.watchOne(booking.id),
        initialData: booking,
        builder: (context, snap) {
          final b = snap.data ?? booking;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(b.pickupAddress, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('${b.litres} L • ₹${b.amount.toStringAsFixed(2)} • ${b.scheduledAt}'),
              const SizedBox(height: 8),
              Text('Status: ${b.status.replaceAll('_', ' ')}', key: const Key('delivery-status')),
              const SizedBox(height: 16),
              PickupMap(booking: b),
              const SizedBox(height: 16),
              if (b.status == 'pending') ...[
                FilledButton(key: const Key('accept'), onPressed: () => service.setStatus(b.id, 'accepted'), child: const Text('Accept')),
                const SizedBox(height: 8),
                OutlinedButton(key: const Key('reject'), onPressed: () => service.setStatus(b.id, 'rejected'), child: const Text('Reject')),
              ] else if (b.nextStatus != null)
                FilledButton(
                  key: const Key('next-status'),
                  onPressed: () => service.setStatus(b.id, b.nextStatus!),
                  child: Text('Mark ${b.nextStatus!.replaceAll('_', ' ')}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
