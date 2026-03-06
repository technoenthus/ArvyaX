import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/journal_entry.dart';
import '../../../data/repositories/journal_repository.dart';

final journalRepositoryProvider = Provider((_) => JournalRepository());

final journalProvider =
    AsyncNotifierProvider<JournalNotifier, List<JournalEntry>>(
  JournalNotifier.new,
);

class JournalNotifier extends AsyncNotifier<List<JournalEntry>> {
  @override
  Future<List<JournalEntry>> build() async {
    final repo = ref.read(journalRepositoryProvider);
    return repo.getAll();
  }

  Future<void> save(JournalEntry entry) async {
    final repo = ref.read(journalRepositoryProvider);
    await repo.save(entry);
    state = AsyncData([entry, ...((state.valueOrNull ?? [])
        .where((e) => e.id != entry.id)
        .toList())]);
  }
}
