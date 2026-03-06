import 'package:hive_flutter/hive_flutter.dart';
import '../models/session_state.dart';

class SessionRepository {
  static const _boxName = 'session_state';
  static const _key = 'active';

  Future<Box> get _box async => Hive.openBox(_boxName);

  Future<void> save(SessionState state) async {
    final box = await _box;
    if (state.isActive && !state.isCompleted) {
      await box.put(_key, state.toMap());
    } else {
      await box.delete(_key);
    }
  }

  Future<SessionState?> load() async {
    final box = await _box;
    final data = box.get(_key);
    if (data == null) return null;
    return SessionState.fromMap(data as Map);
  }

  Future<void> clear() async {
    final box = await _box;
    await box.delete(_key);
  }
}
