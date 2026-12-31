import 'package:flutter/material.dart';

import '../models/driver_booking.dart';
import '../services/driver_service.dart';
import 'delivery_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = DriverService();
  Map<String, dynamic>? _tanker;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _tanker = await _service.myTanker();
      _error = null;
    } catch (e) {
      _error = 'Could not load your tanker: $e';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggleOnline(bool online) async {
    final id = _tanker!['id'] as String;
    try {
      await _service.setOnline(id, online);
      await _load();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not change status: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _tanker == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No tanker is assigned to your account yet. Ask the admin to assign one.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : _content(),
    );
  }

  Widget _content() {
    final tankerId = _tanker!['id'] as String;
    final online = _tanker!['status'] != 'offline';
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(16),
          child: SwitchListTile(
            title: Text(_tanker!['name'] as String),
            subtitle: Text(online ? 'Online — sharing location' : 'Offline'),
            value: online,
            onChanged: _toggleOnline,
          ),
        ),
        Expanded(
          child: StreamBuilder<List<DriverBooking>>(
            stream: _service.watchBookings(tankerId),
            builder: (context, snap) {
              if (snap.hasError)
                return Center(
                  child: Text('Could not load bookings: ${snap.error}'),
                );
              if (!snap.hasData)
                return const Center(child: CircularProgressIndicator());
              final items = snap.data!
                  .where(
                    (b) =>
                        b.status != 'delivered' &&
                        b.status != 'cancelled' &&
                        b.status != 'rejected',
                  )
                  .toList();
              if (items.isEmpty)
                return const Center(child: Text('No active bookings.'));
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (context, i) =>
                    _BookingCard(booking: items[i], service: _service),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.service});
  final DriverBooking booking;
  final DriverService service;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DeliveryScreen(booking: b)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                b.pickupAddress,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${b.litres} L • ₹${b.amount.toStringAsFixed(2)} • ${b.scheduledAt}',
              ),
              Text('Status: ${b.status.replaceAll('_', ' ')}'),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (b.status == 'pending') ...[
                    FilledButton(
                      onPressed: () => service.setStatus(b.id, 'accepted'),
                      child: const Text('Accept'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => service.setStatus(b.id, 'rejected'),
                      child: const Text('Reject'),
                    ),
                  ] else if (b.nextStatus != null)
                    FilledButton(
                      onPressed: () => service.setStatus(b.id, b.nextStatus!),
                      child: Text('Mark ${b.nextStatus!.replaceAll('_', ' ')}'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
