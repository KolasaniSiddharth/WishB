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

  DateTime get nextOccurrence {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var next = DateTime(today.year, date.month, date.day);
    if (next.isBefore(now)) {
      next = DateTime(today.year + 1, date.month, date.day);
    }
    return next;
  }

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return nextOccurrence.difference(today).inDays;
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