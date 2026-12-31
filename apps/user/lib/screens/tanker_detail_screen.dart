import 'package:flutter/material.dart';
import '../models/tanker.dart';
import '../services/booking_service.dart';

class TankerDetailScreen extends StatefulWidget {
  const TankerDetailScreen({super.key, required this.tanker});
  final Tanker tanker;

  @override
  State<TankerDetailScreen> createState() => _TankerDetailScreenState();
}

class _TankerDetailScreenState extends State<TankerDetailScreen> {
  final _address = TextEditingController();
  final _litres = TextEditingController(text: '5000');
  DateTime _when = DateTime.now().add(const Duration(hours: 2));
  bool _saving = false;

  @override
  void dispose() {
    _address.dispose();
    _litres.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(context: context, initialDate: _when, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 60)));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_when));
    if (time == null) return;
    setState(() => _when = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _book() async {
    final litres = int.tryParse(_litres.text.trim());
    if (_address.text.trim().isEmpty) return _snack('Enter the delivery address.');
    if (litres == null || litres <= 0 || litres > widget.tanker.capacityLitres) {
      return _snack('Litres must be between 1 and ${widget.tanker.capacityLitres}.');
    }
    setState(() => _saving = true);
    try {
      await BookingService().create(tankerId: widget.tanker.id, address: _address.text.trim(), litres: litres, scheduledAt: _when);
      if (!mounted) return;
      _snack('Booking sent. The driver will confirm shortly.');
      Navigator.pop(context);
    } catch (e) {
      _snack('Booking failed: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final t = widget.tanker;
    final litres = int.tryParse(_litres.text.trim()) ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(t.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('Registration: ${t.registrationNo}'),
                Text('Capacity: ${t.capacityLitres} litres'),
                Text('Price: ₹${t.pricePerLitre.toStringAsFixed(2)} per litre'),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          TextField(controller: _address, decoration: const InputDecoration(labelText: 'Delivery address', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
            controller: _litres,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Litres', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: _pickDateTime, icon: const Icon(Icons.schedule), label: Text('${_when.day}/${_when.month}/${_when.year}  ${_when.hour.toString().padLeft(2, '0')}:${_when.minute.toString().padLeft(2, '0')}')),
          const SizedBox(height: 16),
          Text('Estimated amount: ₹${(litres * t.pricePerLitre).toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text('Final amount is confirmed by the server.', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 24),
          FilledButton(onPressed: _saving ? null : _book, child: Text(_saving ? 'Sending…' : 'Book now (cash on delivery)')),
        ],
      ),
    );
  }
}
