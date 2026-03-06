import 'package:hive_flutter/hive_flutter.dart';
import '../models/journal_entry.dart';

class JournalRepository {
  static const _boxName = 'journal_entries';

  Future<Box> get _box async => Hive.openBox(_boxName);

  Future<List<JournalEntry>> getAll() async {
    final box = await _box;
    return box.values
        .map((e) => JournalEntry.fromMap(e as Map))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> save(JournalEntry entry) async {
    final box = await _box;
    await box.put(entry.id, entry.toMap());
  }

  Future<JournalEntry?> getById(String id) async {
    final box = await _box;
    final data = box.get(id);
    if (data == null) return null;
    return JournalEntry.fromMap(data as Map);
  }
}
