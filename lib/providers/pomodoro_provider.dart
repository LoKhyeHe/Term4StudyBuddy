import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../core/constants/hive_boxes.dart';
import '../models/pomodoro_settings.dart';

import 'package:web/web.dart' as web;

const _timerSnapshotKey = 'pomodoro_timer_snapshot_v1';

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

class PomodoroSettingsNotifier extends Notifier<PomodoroSettings> {
  @override
  PomodoroSettings build() {
    final box = Hive.box<PomodoroSettings>(HiveBoxes.settings);
    final saved = box.get('settings');
    if (saved != null) return saved;
    final defaults = PomodoroSettings()
      ..workMinutes = 25
      ..restMinutes = 5
      ..autoStartRest = true
      ..autoStartWork = false;
    box.put('settings', defaults);
    return defaults;
  }

  Future<void> setWorkMinutes(int minutes) async {
    final box = Hive.box<PomodoroSettings>(HiveBoxes.settings);
    state.workMinutes = minutes;
    await box.put('settings', state);
    ref.notifyListeners();
  }

  Future<void> setRestMinutes(int minutes) async {
    final box = Hive.box<PomodoroSettings>(HiveBoxes.settings);
    state.restMinutes = minutes;
    await box.put('settings', state);
    ref.notifyListeners();
  }

  Future<void> setAutoStartRest(bool value) async {
    final box = Hive.box<PomodoroSettings>(HiveBoxes.settings);
    state.autoStartRest = value;
    await box.put('settings', state);
    ref.notifyListeners();
  }
}

final pomodoroSettingsProvider =
    NotifierProvider<PomodoroSettingsNotifier, PomodoroSettings>(
      PomodoroSettingsNotifier.new,
    );

// ---------------------------------------------------------------------------
// Timer state
// ---------------------------------------------------------------------------

enum PomodoroPhase { idle, work, rest }

class PomodoroState {
  final PomodoroPhase phase;
  final int totalSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final int completedPomodoros;
  final int? endAtEpochMs;

  const PomodoroState({
    required this.phase,
    required this.totalSeconds,
    required this.remainingSeconds,
    required this.isRunning,
    required this.completedPomodoros,
    this.endAtEpochMs,
  });

  PomodoroState copyWith({
    PomodoroPhase? phase,
    int? totalSeconds,
    int? remainingSeconds,
    bool? isRunning,
    int? completedPomodoros,
    int? endAtEpochMs,
    bool clearEndAtEpochMs = false,
  }) {
    return PomodoroState(
      phase: phase ?? this.phase,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      endAtEpochMs: clearEndAtEpochMs
          ? null
          : (endAtEpochMs ?? this.endAtEpochMs),
    );
  }

  double get progress =>
      totalSeconds == 0 ? 0 : remainingSeconds / totalSeconds;

  String get formattedTime {
    final m = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class PomodoroTimerNotifier extends Notifier<PomodoroState> {
  Timer? _ticker;

  @override
  PomodoroState build() {
    ref.onDispose(() => _ticker?.cancel());
    final settings = ref.watch(pomodoroSettingsProvider);
    final initial = PomodoroState(
      phase: PomodoroPhase.idle,
      totalSeconds: settings.workMinutes * 60,
      remainingSeconds: settings.workMinutes * 60,
      isRunning: false,
      completedPomodoros: 0,
      endAtEpochMs: null,
    );
    var restored = _restoreState(initial);
    if (restored.isRunning) {
      restored = _syncStateWithClock(restored);
      if (restored.isRunning) {
        _startTicker();
      }
    }
    return restored;
  }

  void start() {
    if (state.isRunning) return;
    final newPhase = state.phase == PomodoroPhase.idle
        ? PomodoroPhase.work
        : state.phase;
    final endAt = _nowEpochMs() + (state.remainingSeconds * 1000);
    _setState(
      state.copyWith(phase: newPhase, isRunning: true, endAtEpochMs: endAt),
    );
    _startTicker();
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
    final synced = _syncStateWithClock(state);
    _setState(synced.copyWith(isRunning: false, clearEndAtEpochMs: true));
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    final settings = ref.read(pomodoroSettingsProvider);
    _setState(
      PomodoroState(
        phase: PomodoroPhase.idle,
        totalSeconds: settings.workMinutes * 60,
        remainingSeconds: settings.workMinutes * 60,
        isRunning: false,
        completedPomodoros: state.completedPomodoros,
        endAtEpochMs: null,
      ),
    );
  }

  void applyNewSettings() {
    if (state.isRunning) return;
    final settings = ref.read(pomodoroSettingsProvider);
    _setState(
      PomodoroState(
        phase: PomodoroPhase.idle,
        totalSeconds: settings.workMinutes * 60,
        remainingSeconds: settings.workMinutes * 60,
        isRunning: false,
        completedPomodoros: state.completedPomodoros,
        endAtEpochMs: null,
      ),
    );
  }

  void startBreakNow() {
    _ticker?.cancel();
    _ticker = null;
    final settings = ref.read(pomodoroSettingsProvider);
    final restSecs = settings.restMinutes * 60;
    _setState(
      PomodoroState(
        phase: PomodoroPhase.rest,
        totalSeconds: restSecs,
        remainingSeconds: restSecs,
        isRunning: true,
        completedPomodoros: state.completedPomodoros,
        endAtEpochMs: _nowEpochMs() + (restSecs * 1000),
      ),
    );
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final synced = _syncStateWithClock(state);
    if (synced.isRunning && synced.remainingSeconds > 0) {
      if (synced.remainingSeconds != state.remainingSeconds ||
          synced.endAtEpochMs != state.endAtEpochMs) {
        _setState(synced);
      }
      return;
    }
    _ticker?.cancel();
    _ticker = null;
    _completePhase();
  }

  void _completePhase() {
    final settings = ref.read(pomodoroSettingsProvider);

    if (state.phase == PomodoroPhase.work) {
      _playBeep(frequency: 660);
      final newCount = state.completedPomodoros + 1;
      final restSecs = settings.restMinutes * 60;

      if (settings.autoStartRest) {
        _setState(
          PomodoroState(
            phase: PomodoroPhase.rest,
            totalSeconds: restSecs,
            remainingSeconds: restSecs,
            isRunning: true,
            completedPomodoros: newCount,
            endAtEpochMs: _nowEpochMs() + (restSecs * 1000),
          ),
        );
        _startTicker();
      } else {
        _setState(
          PomodoroState(
            phase: PomodoroPhase.rest,
            totalSeconds: restSecs,
            remainingSeconds: restSecs,
            isRunning: false,
            completedPomodoros: newCount,
            endAtEpochMs: null,
          ),
        );
      }
    } else {
      _playBeep(frequency: 440);
      final workSecs = settings.workMinutes * 60;

      if (settings.autoStartWork) {
        _setState(
          PomodoroState(
            phase: PomodoroPhase.work,
            totalSeconds: workSecs,
            remainingSeconds: workSecs,
            isRunning: true,
            completedPomodoros: state.completedPomodoros,
            endAtEpochMs: _nowEpochMs() + (workSecs * 1000),
          ),
        );
        _startTicker();
      } else {
        _setState(
          PomodoroState(
            phase: PomodoroPhase.idle,
            totalSeconds: workSecs,
            remainingSeconds: workSecs,
            isRunning: false,
            completedPomodoros: state.completedPomodoros,
            endAtEpochMs: null,
          ),
        );
      }
    }
  }

  PomodoroState _restoreState(PomodoroState fallback) {
    final box = Hive.box(HiveBoxes.memory);
    final snapshot = box.get(_timerSnapshotKey);
    if (snapshot is! Map) return fallback;

    final phase = _phaseFromStorage(snapshot['phase'] as String?);
    final totalSeconds = snapshot['totalSeconds'] as int?;
    final remainingSeconds = snapshot['remainingSeconds'] as int?;
    final isRunning = snapshot['isRunning'] as bool?;
    final completedPomodoros = snapshot['completedPomodoros'] as int?;
    final endAtEpochMs = snapshot['endAtEpochMs'] as int?;

    if (phase == null ||
        totalSeconds == null ||
        remainingSeconds == null ||
        isRunning == null ||
        completedPomodoros == null) {
      return fallback;
    }

    if (isRunning && endAtEpochMs == null) {
      return fallback;
    }

    return PomodoroState(
      phase: phase,
      totalSeconds: totalSeconds,
      remainingSeconds: remainingSeconds,
      isRunning: isRunning,
      completedPomodoros: completedPomodoros,
      endAtEpochMs: endAtEpochMs,
    );
  }

  PomodoroState _syncStateWithClock(PomodoroState value) {
    if (!value.isRunning || value.endAtEpochMs == null) return value;

    final millisLeft = value.endAtEpochMs! - _nowEpochMs();
    final secondsLeft = millisLeft <= 0 ? 0 : (millisLeft / 1000).ceil();

    return value.copyWith(remainingSeconds: secondsLeft);
  }

  int _nowEpochMs() => DateTime.now().millisecondsSinceEpoch;

  String _phaseToStorage(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.idle:
        return 'idle';
      case PomodoroPhase.work:
        return 'work';
      case PomodoroPhase.rest:
        return 'rest';
    }
  }

  PomodoroPhase? _phaseFromStorage(String? value) {
    switch (value) {
      case 'idle':
        return PomodoroPhase.idle;
      case 'work':
        return PomodoroPhase.work;
      case 'rest':
        return PomodoroPhase.rest;
      default:
        return null;
    }
  }

  void _setState(PomodoroState next) {
    state = next;
    final box = Hive.box(HiveBoxes.memory);
    box.put(_timerSnapshotKey, {
      'phase': _phaseToStorage(next.phase),
      'totalSeconds': next.totalSeconds,
      'remainingSeconds': next.remainingSeconds,
      'isRunning': next.isRunning,
      'completedPomodoros': next.completedPomodoros,
      'endAtEpochMs': next.endAtEpochMs,
    });
  }

  void _playBeep({double frequency = 880, double duration = 0.3}) {
    try {
      final ctx = web.AudioContext();
      final oscillator = ctx.createOscillator();
      final gain = ctx.createGain();
      oscillator.connect(gain);
      gain.connect(ctx.destination);
      oscillator.type = 'sine';
      oscillator.frequency.value = frequency;
      gain.gain.value = 0.2;
      oscillator.start();
      oscillator.stop(ctx.currentTime + duration);
    } catch (_) {
      // Audio may be blocked before user gesture; silently ignore
    }
  }
}

final pomodoroTimerProvider =
    NotifierProvider<PomodoroTimerNotifier, PomodoroState>(
      PomodoroTimerNotifier.new,
    );
