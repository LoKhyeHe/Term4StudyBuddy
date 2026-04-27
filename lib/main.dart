import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/hive_boxes.dart';
import 'models/pomodoro_settings.dart';
import 'models/revision_session.dart';
import 'models/subject.dart';
import 'models/topic.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(SubjectAdapter());
  Hive.registerAdapter(TopicAdapter());
  Hive.registerAdapter(RevisionSessionAdapter());
  Hive.registerAdapter(PomodoroSettingsAdapter());

  await Hive.openBox<Subject>(HiveBoxes.subjects);
  await Hive.openBox<Topic>(HiveBoxes.topics);
  await Hive.openBox<RevisionSession>(HiveBoxes.revisions);
  await Hive.openBox<PomodoroSettings>(HiveBoxes.settings);
  await Hive.openBox(HiveBoxes.memory);

  runApp(const ProviderScope(child: StudyBuddyApp()));
}
