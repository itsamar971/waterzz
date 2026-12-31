import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tanker.dart';

class TankerService {
  final _db = Supabase.instance.client;

  Future<List<Tanker>> available() async {
    final rows = await _db.from('tankers').select().neq('status', 'offline').order('name');
    return rows.map(Tanker.fromJson).toList();
  }

  Stream<Tanker?> watchOne(String id) {
    return _db
        .from('tankers')
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((rows) => rows.isEmpty ? null : Tanker.fromJson(rows.first));
  }
}
