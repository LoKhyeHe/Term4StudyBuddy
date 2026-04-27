import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/hive_boxes.dart';
import '../models/subject.dart';

const _uuid = Uuid();

final subjectsBoxProvider = Provider<Box<Subject>>(
  (ref) => Hive.box<Subject>(HiveBoxes.subjects),
);

class SubjectNotifier extends Notifier<List<Subject>> {
  @override
  List<Subject> build() {
    final box = ref.watch(subjectsBoxProvider);
    return box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> addSubject(String name, String colorHex) async {
    final box = ref.read(subjectsBoxProvider);
    final subject = Subject()
      ..id = _uuid.v4()
      ..name = name
      ..colorHex = colorHex
      ..createdAt = DateTime.now();
    await box.put(subject.id, subject);
    ref.invalidateSelf();
  }

  Future<void> deleteSubject(String id) async {
    final box = ref.read(subjectsBoxProvider);
    await box.delete(id);

    // Remove associated topics and sessions
    final topicsBox = Hive.box<dynamic>(HiveBoxes.topics);
    final topicKeys = topicsBox.keys
        .where((k) => (topicsBox.get(k) as dynamic).subjectId == id)
        .toList();
    await topicsBox.deleteAll(topicKeys);

    ref.invalidateSelf();
  }

  Future<void> updateSubject(String id, String name, String colorHex) async {
    final box = ref.read(subjectsBoxProvider);
    final subject = box.get(id);
    if (subject == null) return;
    subject.name = name;
    subject.colorHex = colorHex;
    await subject.save();
    ref.invalidateSelf();
  }
}

final subjectNotifierProvider =
    NotifierProvider<SubjectNotifier, List<Subject>>(SubjectNotifier.new);
