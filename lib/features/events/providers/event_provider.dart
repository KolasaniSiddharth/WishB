import 'package:flutter/foundation.dart';

import '../models/event_model.dart';
import '../services/event_service.dart';
import '../services/notification_service.dart';

class EventProvider extends ChangeNotifier {
  EventProvider({
    required EventService eventService,
    required NotificationService notificationService,
  })  : _eventService = eventService,
        _notificationService = notificationService;

  final EventService _eventService;
  final NotificationService _notificationService;
  List<EventModel> _birthdays = [];

  List<EventModel> get birthdays => List.unmodifiable(_birthdays);

  Future<void> loadBirthdays() async {
    final loadedBirthdays = await _eventService.getBirthdays();
    _birthdays = _sortBirthdays(loadedBirthdays);
    notifyListeners();
  }

  Future<void> addBirthday(EventModel event) async {
    await _eventService.addBirthday(event);
    await _notificationService.scheduleBirthdayReminders(event);
    _birthdays = _sortBirthdays([..._birthdays, event]);
    notifyListeners();
  }

  Future<void> deleteBirthday(String id) async {
    await _eventService.deleteBirthday(id);
    await _notificationService.cancelBirthdayReminders(id);
    _birthdays = _birthdays.where((birthday) => birthday.id != id).toList();
    _birthdays = _sortBirthdays(_birthdays);
    notifyListeners();
  }

  List<EventModel> _sortBirthdays(List<EventModel> source) {
    final sorted = [...source];
    sorted.sort(
      (a, b) => a.nextOccurrence.compareTo(b.nextOccurrence),
    );
    return sorted;
  }
}
