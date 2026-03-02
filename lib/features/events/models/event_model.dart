import 'package:hive/hive.dart';

enum ImportanceLevel {
  low,
  medium,
  high,
  critical,
}

class EventModel {
  final String id;
  final String name;
  final DateTime date;
  final ImportanceLevel importance;
  final String? imagePath;

  const EventModel({
    required this.id,
    required this.name,
    required this.date,
    required this.importance,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'importance': importance.name,
      'image_path': imagePath,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    final rawDate = map['date'];
    final parsedDate = switch (rawDate) {
      DateTime value => value,
      String value => DateTime.parse(value),
      _ => throw const FormatException('Invalid or missing date field'),
    };

    return EventModel(
      id: _readRequiredString(map, 'id'),
      name: _readRequiredString(map, 'name'),
      date: parsedDate,
      importance: _importanceFromName(_readRequiredString(map, 'importance')),
      imagePath: map['image_path'] as String?,
    );
  }

  DateTime get nextOccurrence {
    return _nextOccurrenceFrom(DateTime.now());
  }

  int get daysRemaining {
    final now = DateTime.now();
    final today = _startOfDay(now);
    return _nextOccurrenceFrom(now).difference(today).inDays;
  }

  static final Map<String, ImportanceLevel> _importanceByName = {
    for (final level in ImportanceLevel.values) level.name: level,
  };

  static ImportanceLevel _importanceFromName(String name) {
    return _importanceByName[name] ?? ImportanceLevel.medium;
  }

  static String _readRequiredString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    throw FormatException('Invalid or missing "$key" field');
  }

  DateTime _nextOccurrenceFrom(DateTime reference) {
    final today = _startOfDay(reference);
    var next = DateTime(today.year, date.month, date.day);
    if (next.isBefore(reference)) {
      next = DateTime(today.year + 1, date.month, date.day);
    }
    return next;
  }

  static DateTime _startOfDay(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }
}

class ImportanceLevelAdapter extends TypeAdapter<ImportanceLevel> {
  @override
  final int typeId = 0;

  @override
  ImportanceLevel read(BinaryReader reader) {
    final index = reader.readByte();
    return ImportanceLevel.values[index];
  }

  @override
  void write(BinaryWriter writer, ImportanceLevel obj) {
    writer.writeByte(obj.index);
  }
}

class EventModelAdapter extends TypeAdapter<EventModel> {
  @override
  final int typeId = 1;

  @override
  EventModel read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final date = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final importance = ImportanceLevel.values[reader.readByte()];
    final imagePath = reader.readBool() ? reader.readString() : null;

    return EventModel(
      id: id,
      name: name,
      date: date,
      importance: importance,
      imagePath: imagePath,
    );
  }

  @override
  void write(BinaryWriter writer, EventModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeByte(obj.importance.index);
    writer.writeBool(obj.imagePath != null);
    if (obj.imagePath != null) {
      writer.writeString(obj.imagePath!);
    }
  }
}