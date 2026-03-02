import 'package:hive/hive.dart';

import '../../../core/constants/app_constants.dart';
import '../models/event_model.dart';

class EventService {
  Box<EventModel> get _box =>
      Hive.box<EventModel>(AppConstants.birthdaysBoxName);

  Future<List<EventModel>> getBirthdays() async {
    return _box.values.toList();
  }

  Future<void> addBirthday(EventModel event) async {
    await _box.put(event.id, event);
  }

  Future<void> deleteBirthday(String id) async {
    await _box.delete(id);
  }
}
