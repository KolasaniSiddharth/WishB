import 'package:hive/hive.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_logger.dart';
import '../models/event_model.dart';

class EventCacheService {
  Box<EventModel> get _box =>
      Hive.box<EventModel>(AppConstants.birthdaysBoxName);

  Future<List<EventModel>> getBirthdays() async {
    final cached = _box.values.toList();
    logDebug('Loaded ${cached.length} birthdays from cache.');
    return cached;
  }

  Future<void> saveBirthdays(List<EventModel> birthdays) async {
    final deduplicated = <String, EventModel>{
      for (final b in birthdays) b.id: b,
    };
    await _box.putAll(deduplicated);
    await _cleanupDeletedEntries(deduplicated.keys.toSet());
    logDebug('Cached ${deduplicated.length} birthdays locally.');
  }

  Future<void> upsertBirthday(EventModel event) async {
    await _box.put(event.id, event);
    logDebug('Upserted cached birthday: ${event.id}');
  }

  Future<void> deleteBirthday(String id) async {
    await _box.delete(id);
    logDebug('Deleted cached birthday: $id');
  }

  Future<void> _cleanupDeletedEntries(Set<String> activeIds) async {
    final staleKeys = _box.keys
        .whereType<String>()
        .where((key) => !activeIds.contains(key))
        .toList();
    if (staleKeys.isNotEmpty) {
      await _box.deleteAll(staleKeys);
    }
  }
}
