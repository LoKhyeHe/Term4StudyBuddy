import 'package:hive/hive.dart';

part 'topic.g.dart';

@HiveType(typeId: 1)
class Topic extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String subjectId;

  @HiveField(2)
  late String name;

  @HiveField(3)
  late DateTime createdAt;

  @HiveField(4)
  late int order;
}
