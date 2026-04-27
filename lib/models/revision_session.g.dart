// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revision_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RevisionSessionAdapter extends TypeAdapter<RevisionSession> {
  @override
  final int typeId = 2;

  @override
  RevisionSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RevisionSession()
      ..id = fields[0] as String
      ..subjectId = fields[1] as String
      ..topicId = fields[2] as String?
      ..date = fields[3] as DateTime
      ..durationMinutes = fields[4] as int
      ..notes = fields[5] as String?
      ..wasPomodoro = fields[6] as bool;
  }

  @override
  void write(BinaryWriter writer, RevisionSession obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.subjectId)
      ..writeByte(2)
      ..write(obj.topicId)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.durationMinutes)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.wasPomodoro);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RevisionSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
