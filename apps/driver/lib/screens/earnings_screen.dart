import 'package:flutter/material.dart';
import '../services/driver_service.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  final _service = DriverService();
  late Future<double> _total = _load();

  Future<double> _load() async {
    final tanker = await _service.myTanker();
    if (tanker == null) return 0;
    return _service.totalEarnings(tanker['id'] as String);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earnings')),
      body: FutureBuilder<double>(
        future: _total,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Could not load earnings: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Total from delivered bookings'),
              const SizedBox(height: 8),
              Text('₹ ${snap.data!.toStringAsFixed(2)}', style: Theme.of(context).textTheme.displaySmall),
            ]),
          );
        },
      ),
    );
  }
}
