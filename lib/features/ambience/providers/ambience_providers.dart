import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/ambience.dart';
import '../../../data/repositories/ambience_repository.dart';

final ambienceRepositoryProvider = Provider((_) => AmbienceRepository());

final ambiencesProvider =
    AsyncNotifierProvider<AmbiencesNotifier, List<Ambience>>(
  AmbiencesNotifier.new,
);

class AmbiencesNotifier extends AsyncNotifier<List<Ambience>> {
  @override
  Future<List<Ambience>> build() async {
    final repo = ref.read(ambienceRepositoryProvider);
    return repo.loadAmbiences();
  }
}

final searchQueryProvider = StateProvider<String>((_) => '');
final selectedTagProvider = StateProvider<String?>((_) => null);

final filteredAmbiencesProvider = Provider<AsyncValue<List<Ambience>>>((ref) {
  final ambiencesAsync = ref.watch(ambiencesProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final tag = ref.watch(selectedTagProvider);

  return ambiencesAsync.whenData((ambiences) {
    return ambiences.where((a) {
      final matchesQuery = query.isEmpty ||
          a.title.toLowerCase().contains(query) ||
          a.tag.toLowerCase().contains(query) ||
          a.description.toLowerCase().contains(query);
      final matchesTag = tag == null || a.tag == tag;
      return matchesQuery && matchesTag;
    }).toList();
  });
});
