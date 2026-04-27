import 'package:hive/hive.dart';

part 'revision_session.g.dart';

@HiveType(typeId: 2)
class RevisionSession extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String subjectId;

  @HiveField(2)
  String? topicId;

  @HiveField(3)
  late DateTime date;

  @HiveField(4)
  late int durationMinutes;

  @HiveField(5)
  String? notes;

  @HiveField(6)
  late bool wasPomodoro;
}
