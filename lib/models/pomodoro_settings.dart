import 'package:hive/hive.dart';

part 'pomodoro_settings.g.dart';

@HiveType(typeId: 3)
class PomodoroSettings extends HiveObject {
  @HiveField(0)
  late int workMinutes;

  @HiveField(1)
  late int restMinutes;

  @HiveField(2)
  late bool autoStartRest;

  @HiveField(3)
  late bool autoStartWork;
}
