import 'package:flutter/foundation.dart';

import '../../../core/utils/app_logger.dart';
import '../models/event_model.dart';
import '../services/event_cache_service.dart';
import '../services/event_service.dart';
import '../services/notification_service.dart';

class EventProvider extends ChangeNotifier {
  EventProvider({
    required EventService eventService,
    required EventCacheService cacheService,
    required NotificationService notificationService,
  }) : _eventService = eventService,
       _cacheService = cacheService,
       _notificationService = notificationService;

  final EventService _eventService;
  final EventCacheService _cacheService;
  final NotificationService _notificationService;
  List<EventModel> _birthdays = [];
  List<EventModel>? _cachedBirthdaysView;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasLoaded = false;

  List<EventModel> get birthdays =>
      _cachedBirthdaysView ??= List.unmodifiable(_birthdays);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  void clearError() {
    _setError(null);
  }

  Future<void> loadBirthdays({bool forceRefresh = false}) async {
    if (_hasLoaded && !forceRefresh) {
      return;
    }
    _setError(null);

    final cachedBirthdays = await _cacheService.getBirthdays();
    if (cachedBirthdays.isNotEmpty) {
      _replaceBirthdays(_sortBirthdays(_deduplicateById(cachedBirthdays)));
    }

    _setLoading(true);
    final result = await _eventService.getBirthdays();
    if (result.isSuccess) {
      final freshBirthdays = _sortBirthdays(
        _deduplicateById(result.requireData),
      );
      _replaceBirthdays(freshBirthdays);
      await _cacheService.saveBirthdays(freshBirthdays);
      _hasLoaded = true;
      logDebug('Loaded birthdays from Supabase: ${freshBirthdays.length}');
    } else {
      _setError(result.errorMessage ?? 'Failed to load birthdays.');
      logDebug(_errorMessage ?? 'Failed to load birthdays.');
    }

    _setLoading(false);
  }

  Future<void> addBirthday(EventModel event) async {
    _setError(null);
    final result = await _eventService.addBirthday(event);
    if (!result.isSuccess) {
      _setError(result.errorMessage ?? 'Failed to add birthday.');
      throw EventProviderException(_errorMessage!);
    }

    await _notificationService.scheduleBirthdayReminders(event);
    final updatedBirthdays = _sortBirthdays(
      _deduplicateById([..._birthdays, event]),
    );
    _replaceBirthdays(updatedBirthdays);
    await _cacheService.upsertBirthday(event);
    _hasLoaded = true;
    logDebug('Added birthday: ${event.id}');
  }

  Future<void> deleteBirthday(String id) async {
    _setError(null);
    final result = await _eventService.deleteBirthday(id);
    if (!result.isSuccess) {
      _setError(result.errorMessage ?? 'Failed to delete birthday.');
      throw EventProviderException(_errorMessage!);
    }

    await _notificationService.cancelBirthdayReminders(id);
    final updatedBirthdays = _sortBirthdays(
      _birthdays.where((birthday) => birthday.id != id).toList(),
    );
    _replaceBirthdays(updatedBirthdays);
    await _cacheService.deleteBirthday(id);
    logDebug('Deleted birthday: $id');
  }

  List<EventModel> _sortBirthdays(List<EventModel> source) {
    final sorted = [...source];
    sorted.sort((a, b) => a.nextOccurrence.compareTo(b.nextOccurrence));
    return sorted;
  }

  List<EventModel> _deduplicateById(List<EventModel> source) {
    final map = <String, EventModel>{
      for (final event in source) event.id: event,
    };
    return map.values.toList();
  }

  void _replaceBirthdays(List<EventModel> nextBirthdays) {
    _birthdays = nextBirthdays;
    _cachedBirthdaysView = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading == value) {
      return;
    }
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    if (_errorMessage == message) {
      return;
    }
    _errorMessage = message;
    notifyListeners();
  }
}

class EventProviderException implements Exception {
  const EventProviderException(this.message);

  final String message;

  @override
  String toString() => message;
}
