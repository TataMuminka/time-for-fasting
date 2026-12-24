import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/models.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/db/repositories.dart';
import '../../data/services/notification_service.dart';
import '../../app/controllers/app_controller.dart';
import '../plans/plan_controller.dart';
import 'fast_stages.dart';


/// A boundary that passed longer than [grace] ago is not replayed: the app was
/// not running, and starting a fast retroactively would invent data.
bool mayStartFastAt(
  DateTime now,
  DateTime boundary, {
  Duration grace = const Duration(minutes: 15),
}) => !now.isBefore(boundary) && now.difference(boundary) <= grace;

/// After a fast ends, the eating window may still be running. A template that
/// loops with no eating hours never leaves this window open.
bool eatingWindowOpen(DateTime now, DateTime fastEnd, int eatHours) =>
    eatHours > 0 && !now.isAfter(fastEnd.add(Duration(hours: eatHours)));

class FastController extends ChangeNotifier with WidgetsBindingObserver {
  FastController(
    this._repository,
    this._planController,
    this._settings,
    this._notifications, [
    this._app,
  ]);

  final FastRepository _repository;
  final PlanController _planController;
  final SettingsRepository _settings;
  final NotificationService _notifications;
  final AppController? _app;

  int get _accentColor => _app?.notificationAccentColor ?? 0xFF2DD4BF;

  Fast? activeFast;
  List<Fast> history = [];
  Duration get elapsed {
    final fast = activeFast;
    if (fast == null) return Duration.zero;
    final value = DateTime.now().difference(fast.start);
    return value.isNegative ? Duration.zero : value;
  }

  FastStage stage = FastStages.all.first;
  Timer? _timer;
  bool _notified = false;
  DateTime _lastPersistentUpdate = DateTime.fromMillisecondsSinceEpoch(0);
  bool _backgroundServiceRunning = false;
  String? _scheduledLoopKey;
  String? _scheduledFastEndKey;
  DateTime? _nativeHandledTransitionAt;
  DateTime? _suppressTransitionSoundUntil;
  bool _reconciling = false;
  bool _paused = false;

  /// A transition older than this means the app was not running; replaying it
  /// would invent fasts the user never did.
  static const _catchUpGrace = Duration(minutes: 15);

  bool _cycleStoppedByGap = false;

  /// True once, right after a cycle was stopped because of a long gap.
  bool takeCycleStoppedNotice() {
    if (!_cycleStoppedByGap) return false;
    _cycleStoppedByGap = false;
    return true;
  }

  Future<void> init() async {
    WidgetsBinding.instance.addObserver(this);
    await _loadActiveWithCleanup();
    await _reconcileLoop(DateTime.now());
    history = _repository.history();
    await _settings.ensureStatsFromHistory(history);
    await _consumeNativeTransition();
    if (activeFast != null || _planController.isCycleEating) {
      unawaited(_tick());
      _startTimer();
    }
    unawaited(_updatePersistent(force: true));
  }

  bool get isFasting => activeFast != null;
  bool get isEating => activeFast == null && _planController.isCycleEating;
  Duration get eatingRemaining {
    final next = _planController.cycleNextAt;
    if (next == null) return Duration.zero;
    final value = next.difference(DateTime.now());
    return value.isNegative ? Duration.zero : value;
  }

  int get eatingHours => _planController.cycleEatHours;
  DateTime? get nextFastAt => _planController.cycleNextAt;
  bool get isScheduled =>
      activeFast != null && activeFast!.start.isAfter(DateTime.now());
  int get targetHours => activeFast?.targetHours ?? _planController.targetHours;
  int get targetMinutes =>
      activeFast?.plannedMinutes ?? _planController.targetHours * 60;
  double get progress => activeFast?.progress ?? 0;
  FastStage get nextStage => FastStages.next(stage) ?? stage;
  Duration get remaining => Duration(minutes: targetMinutes) - elapsed;
  Duration get untilStart {
    final start = activeFast?.start;
    if (start == null) return Duration.zero;
    final value = start.difference(DateTime.now());
    return value.isNegative ? Duration.zero : value;
  }

  int get totalFasts => _settings.statsFasts;

  int get streak {
    final days = history
        .where((fast) => fast.end != null)
        .map(
          (fast) => DateTime(fast.start.year, fast.start.month, fast.start.day),
        )
        .toSet();
    if (days.isEmpty) return 0;
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    if (!days.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var value = 0;
    while (days.contains(cursor)) {
      value++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return value;
  }

  double get totalHours => _settings.statsTotalMinutes / 60;

  double get longestHours => _settings.statsLongestMinutes / 60;

  int get daysWithFasts => _settings.statsDays;

  Future<void> startFast() async {
    if (activeFast != null) return;
    final existing = _repository.active();
    if (existing != null) {
      await _repository.closeStaleActive(keepId: existing.id);
      activeFast = existing;
      _tick();
      _startTimer();
      notifyListeners();
      return;
    }
    final plan = _planController.activePlan;
    if (plan == null) return;
    final target = _planController.targetHours;
    if (target <= 0) return;
    final now = DateTime.now();
    if (_planController.activePlanLoops) {
      await _planController.markFasting(start: now, fastingHours: target);
    }
    activeFast = await _repository.start(
      targetHours: target,
      targetMinutes: target * 60,
      planName: plan.name,
      start: now,
    );
    stage = FastStages.all.first;
    _notified = false;
    _startTimer();
    unawaited(_updatePersistent(force: true));
    notifyListeners();
  }

  Future<void> startCustomFast({
    required DateTime start,
    required DateTime end,
  }) async {
    if (activeFast != null) return;
    final existing = _repository.active();
    if (existing != null) {
      await _repository.closeStaleActive(keepId: existing.id);
      activeFast = existing;
      _tick();
      _startTimer();
      notifyListeners();
      return;
    }
    final minutes = end.difference(start).inMinutes.clamp(1, 999 * 60).toInt();
    final target = (minutes / 60).ceil().clamp(1, 999).toInt();
    activeFast = await _repository.start(
      targetHours: target,
      targetMinutes: minutes,
      planName: 'Flexi',
      start: start,
    );
    final elapsedNow = DateTime.now().isAfter(start)
        ? DateTime.now().difference(start)
        : Duration.zero;
    stage = FastStages.forElapsed(elapsedNow);
    _notified = false;
    _startTimer();
    unawaited(_updatePersistent(force: true));
    notifyListeners();
  }

  Future<void> cancelScheduledFast() async {
    final fast = activeFast;
    if (fast == null) return;
    await _repository.delete(fast);
    _timer?.cancel();
    _timer = null;
    activeFast = null;
    stage = FastStages.all.first;
    _notified = false;
    history = _repository.history();
    unawaited(_updatePersistent(force: true));
    notifyListeners();
  }

  Future<Fast?> stopFast() async {
    final fast = activeFast;
    if (fast == null) return null;
    if (_planController.activePlanLoops) {
      await _planController.stopCycle();
    }
    await _repository.stop(fast);
    await _repository.closeStaleActive(keepId: fast.id);
    await _settings.recordCompletedFast(
      start: fast.start,
      minutes: fast.duration.inMinutes,
    );
    _timer?.cancel();
    _timer = null;
    activeFast = null;
    stage = FastStages.all.first;
    _notified = false;
    history = _repository.history();
    if (_settings.soundFastEnd) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
    unawaited(_updatePersistent(force: true));
    notifyListeners();
    return fast;
  }

  Future<void> cancelCycle() async {
    await _planController.stopCycle();
    _timer?.cancel();
    _timer = null;
    activeFast = null;
    stage = FastStages.all.first;
    _notified = false;
    unawaited(_updatePersistent(force: true));
    notifyListeners();
  }

  Future<void> updateFastTimes(
    Fast fast, {
    DateTime? start,
    DateTime? end,
  }) async {
    final previousEnd = fast.start.add(fast.targetDuration);
    final newEnd = end ?? previousEnd;
    if (start != null) fast.start = start;
    final minutes = newEnd
        .difference(fast.start)
        .inMinutes
        .clamp(1, 999 * 60)
        .toInt();
    fast.targetMinutes = minutes;
    fast.targetHours = (minutes / 60).ceil().clamp(1, 999).toInt();
    await _repository.update(fast);
    activeFast = fast;
    history = _repository.history();
    if (_planController.activePlan?.loopEnabled == true) {
      await _planController.markFasting(
        start: fast.start,
        fastingHours: fast.targetHours,
      );
    }
    _notified = false;
    stage = FastStages.forElapsed(elapsed);
    unawaited(_updatePersistent(force: true));
    notifyListeners();
  }

  Future<void> resetStats() async {
    await _settings.resetStats();
    notifyListeners();
  }

  Future<void> updateFastDetails(Fast fast, {int? rating, String? note}) async {
    fast.rating = rating;
    fast.note = note;
    await _repository.update(fast);
    history = _repository.history();
    notifyListeners();
  }

  Future<void> deleteFast(Fast fast) async {
    if (activeFast?.id == fast.id) {
      _timer?.cancel();
      _timer = null;
      activeFast = null;
      stage = FastStages.all.first;
      _notified = false;
    }
    await _repository.delete(fast);
    history = _repository.history();
    unawaited(_updatePersistent(force: true));
    notifyListeners();
  }

  Future<void> addNoteToActiveFast(String note) async {
    final fast = activeFast;
    if (fast == null) return;
    fast.note = note;
    await _repository.update(fast);
    activeFast = fast;
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(_tick()),
    );
  }

  Future<void> _tick() async {
    if (_paused || _reconciling) return;
    final now = DateTime.now();
    if (await _reconcileLoop(now)) return;
    final fast = activeFast;
    final plan = _planController.activePlan;
    final loop = _planController.activePlanLoops;
    final cycleNext =
        plan?.cycleNextAt ??
        (loop && fast != null ? fast.start.add(fast.targetDuration) : null);

    if (fast != null) {
      final currentElapsed = now.isAfter(fast.start)
          ? now.difference(fast.start)
          : Duration.zero;
      stage = FastStages.forElapsed(currentElapsed);
      if (loop &&
          (plan?.cyclePhase == 'fasting' || plan?.cyclePhase == null) &&
          cycleNext != null &&
          !now.isBefore(cycleNext)) {
        await _consumeNativeTransition();
        await _completeCycleFast(cycleNext);
        return;
      }
      if (!_notified &&
          currentElapsed >= Duration(minutes: fast.plannedMinutes) &&
          _settings.notificationsEnabled) {
        _notified = true;
        final plannedEnd = fast.start.add(
          Duration(minutes: fast.plannedMinutes),
        );
        // If the native alarm already showed the alert, do not repeat it.
        final nativeAt = _nativeHandledTransitionAt;
        final shownNatively =
            nativeAt != null &&
            nativeAt.difference(plannedEnd).abs() <
                const Duration(minutes: 10);
        if (!shownNatively) {
          unawaited(
            _notifications.showFastComplete(
              title: _text('fast_completed'),
              body: _text('fast_completed_body', '${fast.targetHours}'),
              sound: _settings.soundFastEnd,
              accentColor: _accentColor,
            ),
          );
        }
        unawaited(_notifications.markTransitionHandled(plannedEnd));
      }
      unawaited(_updatePersistent());
      notifyListeners();
      return;
    }

    if (loop &&
        plan?.cyclePhase == 'eating' &&
        cycleNext != null &&
        !now.isBefore(cycleNext)) {
      await _consumeNativeTransition();
      if (!mayStartFastAt(now, cycleNext, grace: _catchUpGrace)) {
        await _stopCycleAfterGap();
        notifyListeners();
        return;
      }
      await _startNextCycleFast(cycleNext);
      return;
    }

    if (isEating) {
      unawaited(_updatePersistent());
      notifyListeners();
      return;
    }
    _timer?.cancel();
    _timer = null;
  }

  Future<bool> _reconcileLoop(DateTime now) async {
    final plan = _planController.activePlan;
    if (plan == null || !_planController.activePlanLoops) return false;
    if (_reconciling) return false;
    _reconciling = true;
    var changed = false;
    try {
      final fast = activeFast;
      if (fast != null) {
        final next = fast.start.add(fast.targetDuration);
        if (!now.isBefore(next)) {
          // Closing a fast that was really running is not invented data.
          await _completeCycleFast(next, silent: true);
          changed = true;
          final eatHours = _planController.cycleEatHours;
          if (!eatingWindowOpen(now, next, eatHours)) {
            // The eating window is over too: do not start a fast retroactively.
            await _stopCycleAfterGap();
          }
        }
      } else if (_planController.isCycleEating) {
        final next = _planController.cycleNextAt;
        if (next != null && !now.isBefore(next)) {
          if (!mayStartFastAt(now, next, grace: _catchUpGrace)) {
            await _stopCycleAfterGap();
            changed = true;
          } else {
            await _startNextCycleFast(next, silent: true);
            changed = true;
          }
        }
      }
    } finally {
      _reconciling = false;
    }
    if (changed) {
      history = _repository.history();
      stage = activeFast == null
          ? FastStages.all.first
          : FastStages.forElapsed(elapsed);
      _notified = false;
      notifyListeners();
      unawaited(_updatePersistent(force: true));
    }
    return changed;
  }

  Future<void> _stopCycleAfterGap() async {
    await _planController.stopCycle();
    _cycleStoppedByGap = true;
  }

  Future<void> _completeCycleFast(DateTime end, {bool silent = false}) async {
    final fast = activeFast;
    if (fast == null) return;
    fast.end = end;
    fast.updatedAt = DateTime.now();
    await _repository.update(fast);
    await _settings.recordCompletedFast(
      start: fast.start,
      minutes: fast.duration.inMinutes,
    );
    activeFast = null;
    stage = FastStages.all.first;
    _notified = false;
    history = _repository.history();
    if (!silent && _settings.soundFastEnd && _shouldPlayTransitionSound(end)) {
      await _notifications.markTransitionHandled(end);
      unawaited(
        _notifications.showPhaseAlert(
          title: _text('fast_completed'),
          body: _text('eating_break'),
          sound: true,
          accentColor: _accentColor,
        ),
      );
    }
    await _planController.markEating(
      start: end,
      eatHours: _planController.cycleEatHours,
    );
    if (!silent) {
      unawaited(_updatePersistent(force: true));
      notifyListeners();
    }
  }

  Future<void> _startNextCycleFast(
    DateTime start, {
    bool silent = false,
  }) async {
    final plan = _planController.activePlan;
    if (plan == null) return;
    final target = _planController.targetHours;
    if (target <= 0) return;
    activeFast = await _repository.start(
      targetHours: target,
      targetMinutes: target * 60,
      planName: plan.name,
      start: start,
    );
    await _planController.markFasting(start: start, fastingHours: target);
    if (!silent &&
        _settings.soundCycleStart &&
        _shouldPlayTransitionSound(start)) {
      await _notifications.markTransitionHandled(start);
      unawaited(
        _notifications.showPhaseAlert(
          title: _text('new_fast_started'),
          body: _text('fasting'),
          sound: true,
          accentColor: _accentColor,
        ),
      );
    }
    final now = DateTime.now();
    final elapsedNow = now.isAfter(start)
        ? now.difference(start)
        : Duration.zero;
    stage = FastStages.forElapsed(elapsedNow);
    _notified = false;
    _startTimer();
    if (!silent) {
      unawaited(_updatePersistent(force: true));
      notifyListeners();
    }
  }

  Future<void> refreshNotifications() async {
    await _updatePersistent(force: true);
  }

  /// Stops the timer while something else rewrites the database (a backup
  /// import); otherwise a tick could write with ids that no longer exist.
  void pause() {
    _paused = true;
    _timer?.cancel();
    _timer = null;
  }

  Future<void> resume() async {
    _paused = false;
    await reload();
  }

  Future<void> reload() async {
    _timer?.cancel();
    _timer = null;
    await _loadActiveWithCleanup();
    history = _repository.history();
    stage = FastStages.all.first;
    _notified = false;
    if (activeFast != null || _planController.isCycleEating) {
      unawaited(_tick());
      _startTimer();
    } else {
      unawaited(_updatePersistent(force: true));
      notifyListeners();
    }
  }

  Future<void> _loadActiveWithCleanup() async {
    final actives = _repository.activeAll();
    if (actives.isEmpty) {
      activeFast = null;
      return;
    }
    final keep = actives.first;
    await _repository.closeStaleActive(keepId: keep.id);
    activeFast = keep;
  }

  Future<void> _syncBackgroundService({required bool enabled}) async {
    final shouldRun = enabled && (activeFast != null || isEating);
    if (shouldRun == _backgroundServiceRunning) return;
    _backgroundServiceRunning = shouldRun;
    if (shouldRun) {
      await _notifications.startFastingService();
    } else {
      await _notifications.stopFastingService();
    }
  }

  String _text(String key, [String? arg]) {
    final values = _notificationTexts[key]!;
    final language = _app?.locale.languageCode ?? _settings.locale;
    var text = values[language] ?? values['en']!;
    if (arg != null) text = text.replaceFirst('{}', arg);
    return text;
  }

  String _remainingText(Duration value) =>
      _text('remaining', FastStages.formatShort(value));

  Future<void> _syncLoopAlarm() async {
    final plan = _planController.activePlan;
    final current = activeFast;
    final hasCurrent = current != null;
    if (plan == null ||
        !_planController.activePlanLoops ||
        (!hasCurrent && !isEating)) {
      if (_scheduledLoopKey != null) {
        _scheduledLoopKey = null;
        await _notifications.cancelLoopAlarm();
      }
      return;
    }
    final nextAt =
        plan.cycleNextAt ??
        (hasCurrent ? current.start.add(current.targetDuration) : null);
    if (nextAt == null) return;
    final fastingHours = current?.targetHours ?? _planController.targetHours;
    final eatingHours = plan.eatHours ?? _planController.cycleEatHours;
    if (fastingHours <= 0 || eatingHours <= 0) {
      if (_scheduledLoopKey != null) {
        _scheduledLoopKey = null;
        await _notifications.cancelLoopAlarm();
      }
      return;
    }
    final nextIsEating = hasCurrent;
    final planLabel = '$fastingHours:$eatingHours';
    final eatingTitle = _text('eating_break');
    final fastingTitle = _text('fasting');
    final labelNextFast = _text('next_fast');
    final labelTarget = _text('target');
    final labelEnd = _text('end');
    final labelStart = _text('start');
    final labelFast = _text('fast');
    final labelBreak = _text('break');
    final alertFastEnd = _text('fast_completed');
    final alertFastStart = _text('new_fast_started');
    final key =
        '${nextAt.millisecondsSinceEpoch}|$nextIsEating|$planLabel|$fastingHours|$eatingHours|'
        '$eatingTitle|$fastingTitle|$labelNextFast|$labelTarget|$labelEnd|'
        '$labelStart|$labelFast|$labelBreak|$alertFastEnd|$alertFastStart|'
        '${_settings.soundFastEnd}|${_settings.soundCycleStart}|$_accentColor';
    if (key == _scheduledLoopKey) return;
    _scheduledLoopKey = key;
    await _notifications.scheduleLoopAlarm(
      mode: planLabel,
      fastingHours: fastingHours,
      eatingHours: eatingHours,
      nextAt: nextAt,
      nextPhaseEating: nextIsEating,
      eatingTitle: eatingTitle,
      fastingTitle: fastingTitle,
      labelNextFast: labelNextFast,
      labelTarget: labelTarget,
      labelEnd: labelEnd,
      labelStart: labelStart,
      labelFast: labelFast,
      labelBreak: labelBreak,
      alertFastEnd: alertFastEnd,
      alertFastStart: alertFastStart,
      soundFastEnd: _settings.soundFastEnd,
      soundCycleStart: _settings.soundCycleStart,
      accentColor: _accentColor,
    );
  }

  /// One alarm for the end of a single (non-looping) fast. The Flutter ticker
  /// is stopped while the app is in the background, so without it the "fast
  /// completed" alert appeared only after the app was opened again.
  Future<void> _syncFastEndAlarm() async {
    final fast = activeFast;
    final loop = _planController.activePlanLoops;
    if (fast == null || loop) {
      if (_scheduledFastEndKey != null) {
        _scheduledFastEndKey = null;
        await _notifications.cancelFastEndAlarm();
      }
      return;
    }
    final plannedEnd = fast.start.add(Duration(minutes: fast.plannedMinutes));
    final title = _text('fast_completed');
    final body = _text('fast_completed_body', '${fast.targetHours}');
    final sound = _settings.soundFastEnd;
    final key =
        '${plannedEnd.millisecondsSinceEpoch}|$title|$body|$sound|$_accentColor';
    if (key == _scheduledFastEndKey) return;
    _scheduledFastEndKey = key;
    await _notifications.scheduleFastEndAlarm(
      at: plannedEnd,
      title: title,
      body: body,
      sound: sound,
      accentColor: _accentColor,
    );
  }

  Future<void> _updatePersistent({bool force = false}) async {
    try {
      if (!_settings.notificationsEnabled) {
        await _notifications.cancelPersistentFast();
        await _syncBackgroundService(enabled: false);
        _scheduledLoopKey = null;
        await _notifications.cancelLoopAlarm();
        _scheduledFastEndKey = null;
        await _notifications.cancelFastEndAlarm();
        return;
      }
      // The persistent card is one setting; phase alerts and the end-of-fast
      // alarm are another. Turning the card off must not silence them.
      final showCard = _settings.persistentNotification;
      await _syncBackgroundService(enabled: showCard);
      await _syncLoopAlarm();
      await _syncFastEndAlarm();
      if (!showCard) {
        await _notifications.cancelPersistentFast();
        return;
      }
      final now = DateTime.now();
      if (!force &&
          now.difference(_lastPersistentUpdate) < const Duration(seconds: 30)) {
        return;
      }
      _lastPersistentUpdate = now;
      final fast = activeFast;
      if (fast != null) {
        final totalSeconds = fast.plannedMinutes * 60;
        final percent = totalSeconds <= 0
            ? 0
            : (elapsed.inSeconds / totalSeconds * 100).clamp(0, 100).toInt();
        final remaining = Duration(minutes: fast.plannedMinutes) - elapsed;
        final eatHours =
            _planController.activePlan?.eatHours ??
            _planController.cycleEatHours;
        final planLabel = '${fast.targetHours}:$eatHours';
        final plannedEnd = fast.start.add(
          Duration(minutes: fast.plannedMinutes),
        );
        final detail1 =
            '${_text('target')} ${fast.targetHours} h · '
            '${_remainingText(remaining.isNegative ? Duration.zero : remaining)}';
        final detail2 =
            '${_text('start')} ${DateFormat('HH:mm').format(fast.start)} · '
            '${_text('end')} ${DateFormat('HH:mm').format(plannedEnd)}';
        await _notifications.showPersistentFast(
          title: _text('fasting'),
          plan: planLabel,
          detail1: detail1,
          detail2: detail2,
          progress: percent,
          chronometerBase: fast.start,
          countDown: false,
          progressStart: fast.start,
          progressEnd: plannedEnd,
          accentColor: _accentColor,
        );
        return;
      }
      if (isEating) {
        final totalHours = _planController.cycleEatHours;
        final totalSeconds = totalHours * 3600;
        final percent = totalSeconds <= 0
            ? 0
            : (1 - eatingRemaining.inSeconds / totalSeconds) * 100;
        final planLabel =
            '${_planController.targetHours}:${_planController.cycleEatHours}';
        final nextFast = nextFastAt ?? now;
        final detail1 =
            '${_text('next_fast')} ${DateFormat('HH:mm').format(nextFast)}';
        final detail2 =
            '${_text('fast')} ${_planController.targetHours} h · '
            '${_text('break')} ${_planController.cycleEatHours} h';
        await _notifications.showPersistentFast(
          title: _text('eating_break'),
          plan: planLabel,
          detail1: detail1,
          detail2: detail2,
          progress: percent.clamp(0, 100).toInt(),
          chronometerBase: nextFast,
          countDown: true,
          progressStart: nextFast.subtract(Duration(hours: totalHours)),
          progressEnd: nextFast,
          accentColor: _accentColor,
        );
        return;
      }
      await _notifications.cancelPersistentFast();
    } catch (_) {
      // A notification permission can be denied or a channel unavailable.
    }
  }

  Future<void> _consumeNativeTransition() async {
    final handled = await _notifications.consumeNativeTransition();
    if (handled != null) {
      _nativeHandledTransitionAt = handled;
      _suppressTransitionSoundUntil = DateTime.now().add(
        const Duration(seconds: 5),
      );
    }
  }

  bool _shouldPlayTransitionSound(DateTime transitionAt) {
    final suppressUntil = _suppressTransitionSoundUntil;
    if (suppressUntil != null && DateTime.now().isBefore(suppressUntil)) {
      _nativeHandledTransitionAt = null;
      return false;
    }
    return !_wasHandledNatively(transitionAt);
  }

  bool _wasHandledNatively(DateTime transitionAt) {
    final handled = _nativeHandledTransitionAt;
    _nativeHandledTransitionAt = null;
    if (handled == null) return false;
    return handled.difference(transitionAt).abs() < const Duration(minutes: 10);
  }

  Future<void> _onResumed() async {
    await _consumeNativeTransition();
    if (activeFast != null || isEating) _startTimer();
    await _tick();
    await _updatePersistent(force: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_onResumed());
    } else if (state == AppLifecycleState.paused) {
      // The native notification has its own chronometer. Stopping the Dart
      // ticker in the background avoids waking the UI isolate every second.
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }
}

/// Notification strings used where no widget context is available.
const _notificationTexts = <String, Map<String, String>>{
  'fast_completed': {
    'pl': 'Post ukończony',
    'en': 'Fast completed',
    'hi': 'उपवास पूरा',
    'de': 'Fasten abgeschlossen',
  },
  'fast_completed_body': {
    'pl': 'Minęło {} h. Sprawdź swój etap i zakończ post.',
    'en': '{} h elapsed. Check your stage and finish the fast.',
    'hi': '{} h बीत गए। अपना चरण देखें और उपवास समाप्त करें।',
    'de': '{} Std. vergangen. Prüfe deine Phase und beende das Fasten.',
  },
  'eating_break': {
    'pl': 'Przerwa na jedzenie',
    'en': 'Eating break',
    'hi': 'खाने का विराम',
    'de': 'Essenspause',
  },
  'new_fast_started': {
    'pl': 'Nowy post rozpoczęty',
    'en': 'New fast started',
    'hi': 'नया उपवास शुरू',
    'de': 'Neues Fasten gestartet',
  },
  'fasting': {
    'pl': 'Post trwa',
    'en': 'Fasting',
    'hi': 'उपवास जारी',
    'de': 'Fasten läuft',
  },
  'next_fast': {
    'pl': 'Następny post',
    'en': 'Next fast',
    'hi': 'अगला उपवास',
    'de': 'Nächstes Fasten',
  },
  'target': {'pl': 'Cel', 'en': 'Target', 'hi': 'लक्ष्य', 'de': 'Ziel'},
  'end': {'pl': 'Koniec', 'en': 'End', 'hi': 'समाप्ति', 'de': 'Ende'},
  'start': {'pl': 'Start', 'en': 'Start', 'hi': 'प्रारंभ', 'de': 'Start'},
  'fast': {'pl': 'Post', 'en': 'Fast', 'hi': 'उपवास', 'de': 'Fasten'},
  'break': {'pl': 'Przerwa', 'en': 'Break', 'hi': 'विराम', 'de': 'Pause'},
  'remaining': {
    'pl': 'Pozostało {}',
    'en': '{} remaining',
    'hi': '{} शेष',
    'de': 'Noch {}',
  },
};
