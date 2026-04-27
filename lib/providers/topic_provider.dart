import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/hive_boxes.dart';
import '../models/topic.dart';

const _uuid = Uuid();

final topicsBoxProvider = Provider<Box<Topic>>(
  (ref) => Hive.box<Topic>(HiveBoxes.topics),
);

final topicsForSubjectProvider =
    Provider.family<List<Topic>, String>((ref, subjectId) {
  final box = ref.watch(topicsBoxProvider);
  return box.values
      .where((t) => t.subjectId == subjectId)
      .toList()
    ..sort((a, b) => a.order.compareTo(b.order));
});

class TopicNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> addTopic(String subjectId, String name) async {
    final box = ref.read(topicsBoxProvider);
    final existingCount = box.values
        .where((t) => t.subjectId == subjectId)
        .length;
    final topic = Topic()
      ..id = _uuid.v4()
      ..subjectId = subjectId
      ..name = name
      ..createdAt = DateTime.now()
      ..order = existingCount;
    await box.put(topic.id, topic);
    ref.invalidate(topicsForSubjectProvider(subjectId));
  }

  Future<void> deleteTopic(String id, String subjectId) async {
    final box = ref.read(topicsBoxProvider);
    await box.delete(id);
    // Compact order values after deletion
    final remaining = box.values
        .where((t) => t.subjectId == subjectId)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    for (var i = 0; i < remaining.length; i++) {
      remaining[i].order = i;
      await remaining[i].save();
    }
    ref.invalidate(topicsForSubjectProvider(subjectId));
  }

  Future<void> reorder(
      String subjectId, int oldIndex, int newIndex) async {
    final topics = ref.read(topicsForSubjectProvider(subjectId));
    final reordered = List<Topic>.from(topics);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);
    for (var i = 0; i < reordered.length; i++) {
      reordered[i].order = i;
      await reordered[i].save();
    }
    ref.invalidate(topicsForSubjectProvider(subjectId));
  }
}

final topicNotifierProvider =
    NotifierProvider<TopicNotifier, void>(TopicNotifier.new);
