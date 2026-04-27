// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pomodoro_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PomodoroSettingsAdapter extends TypeAdapter<PomodoroSettings> {
  @override
  final int typeId = 3;

  @override
  PomodoroSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PomodoroSettings()
      ..workMinutes = fields[0] as int
      ..restMinutes = fields[1] as int
      ..autoStartRest = fields[2] as bool
      ..autoStartWork = fields[3] as bool;
  }

  @override
  void write(BinaryWriter writer, PomodoroSettings obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.workMinutes)
      ..writeByte(1)
      ..write(obj.restMinutes)
      ..writeByte(2)
      ..write(obj.autoStartRest)
      ..writeByte(3)
      ..write(obj.autoStartWork);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PomodoroSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
