import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/hive_boxes.dart';
import '../models/revision_session.dart';

const _uuid = Uuid();

final revisionsBoxProvider = Provider<Box<RevisionSession>>(
  (ref) => Hive.box<RevisionSession>(HiveBoxes.revisions),
);

final revisionsProvider = Provider<List<RevisionSession>>((ref) {
  final box = ref.watch(revisionsBoxProvider);
  return box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
});

final revisionsForSubjectProvider =
    Provider.family<List<RevisionSession>, String>((ref, subjectId) {
  return ref
      .watch(revisionsProvider)
      .where((s) => s.subjectId == subjectId)
      .toList();
});

final totalStudyMinutesProvider = Provider<int>((ref) {
  return ref
      .watch(revisionsProvider)
      .fold(0, (sum, s) => sum + s.durationMinutes);
});

final weeklySessionCountProvider = Provider<int>((ref) {
  final cutoff = DateTime.now().subtract(const Duration(days: 7));
  return ref
      .watch(revisionsProvider)
      .where((s) => s.date.isAfter(cutoff))
      .length;
});

class RevisionNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> addSession({
    required String subjectId,
    String? topicId,
    required int durationMinutes,
    String? notes,
    bool wasPomodoro = false,
    DateTime? date,
  }) async {
    final box = ref.read(revisionsBoxProvider);
    final session = RevisionSession()
      ..id = _uuid.v4()
      ..subjectId = subjectId
      ..topicId = topicId
      ..date = date ?? DateTime.now()
      ..durationMinutes = durationMinutes
      ..notes = notes
      ..wasPomodoro = wasPomodoro;
    await box.put(session.id, session);
    ref.invalidate(revisionsProvider);
  }

  Future<void> deleteSession(String id) async {
    final box = ref.read(revisionsBoxProvider);
    await box.delete(id);
    ref.invalidate(revisionsProvider);
  }
}

final revisionNotifierProvider =
    NotifierProvider<RevisionNotifier, void>(RevisionNotifier.new);
