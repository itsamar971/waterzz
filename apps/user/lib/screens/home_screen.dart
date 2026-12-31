import 'package:flutter/material.dart';
import '../models/tanker.dart';
import '../services/tanker_service.dart';
import 'tanker_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = TankerService();
  final _search = TextEditingController();
  late Future<List<Tanker>> _future = _service.available();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _future = _service.available());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available tankers')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Tanker>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [Padding(padding: const EdgeInsets.all(24), child: Text('Could not load tankers. Pull down to retry.\n${snap.error}'))]);
            }
            final query = _search.text.trim().toLowerCase();
            final items = (snap.data ?? []).where((t) => query.isEmpty || t.name.toLowerCase().contains(query)).toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search tankers', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No tankers available right now.')),
                for (final t in items)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.local_shipping)),
                      title: Text(t.name),
                      subtitle: Text('${t.capacityLitres} L • ₹${t.pricePerLitre.toStringAsFixed(2)} / litre • ${t.status}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TankerDetailScreen(tanker: t))),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
