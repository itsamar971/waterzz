import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../mock/mock_store.dart';
import '../models/tanker.dart';

class TankerService {
  Future<List<Tanker>> available() async {
    if (isMock) return MockStore.tankers.value.where((t) => t.status != 'offline').toList();
    final rows = await Supabase.instance.client.from('tankers').select().neq('status', 'offline').order('name');
    return rows.map(Tanker.fromJson).toList();
  }

  Stream<Tanker?> watchOne(String id) {
    if (isMock) {
      return MockStore.watch(MockStore.tankers).map((list) => list.where((t) => t.id == id).firstOrNull);
    }
    return Supabase.instance.client
        .from('tankers')
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((rows) => rows.isEmpty ? null : Tanker.fromJson(rows.first));
  }
}
