// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'lines.dart';
import 'services/widget_bridge.dart';

/// Runs Monika's talking, like in MAS:
/// - she greets once when the app opens (the tour on the very first start),
/// - when she has finished, the textbox hides and she just sits there,
/// - tapping only continues if she has more to say,
/// - some chatter lines are questions with answer buttons,
/// - now and then she says something by herself (Random chatter),
///   but never during quiet hours.
class Conversation extends ChangeNotifier {
  Conversation(this.state, this.lines);

  final AppState state;
  Lines lines;
  final _queue = <Said>[];
  final _rng = Random();
  Timer? _chatterTimer;
  Timer? _quietCheck;
  bool _wasQuiet = false;

  Said? _current;
  bool _inTour = false;

  // kisses in a row
  int _kisses = 0;
  DateTime? _lastKiss;

  /// What's on screen, or null when the textbox is hidden.
  Said? get current => _current;
  bool get talking => _current != null;
  bool get hasMore => _queue.isNotEmpty;
  bool get inTour => _inTour;

  /// Called when the app opens or comes back to the front.
  void greet({required bool firstStart}) {
    if (firstStart && !state.tourDone && lines.has('tour_welcome')) {
      startTour();
    } else {
      sayFrom(lines.openingSituation(firstStart: firstStart));
    }
    state.markOpened();
    _wasQuiet = state.isQuietNow();
    _planChatter();
    _quietCheck?.cancel();
    _quietCheck = Timer.periodic(const Duration(minutes: 1), (_) => _checkQuiet());
  }

  // --- saying things ------------------------------------------------------------
  void say(List<String> parts) {
    if (parts.isEmpty) return;
    _queue
      ..clear()
      ..addAll(parts.skip(1).map((t) => Said('', t)));
    _show(Said('', parts.first));
  }

  void sayFrom(String situation, {Map<String, String> extra = const {}}) =>
      say([lines.pick(situation, extra: extra)]);

  void _show(Said s) {
    _current = s;
    state.addToHistory(s.text);
    WidgetBridge.showLine(state, s.text);
    notifyListeners();
  }

  /// The user tapped the finished textbox: next part, or hide the box.
  void next() {
    if (_current?.isQuestion ?? false) return; // waits for an answer button
    if (_queue.isNotEmpty) {
      _show(_queue.removeAt(0));
    } else {
      if (_inTour) {
        _inTour = false;
        state.setTourDone();
      }
      _current = null;
      notifyListeners();
    }
  }

  /// An answer button was tapped: she replies.
  void answer(Choice c) {
    _queue.clear();
    _show(Said('', c.response));
  }

  /// "Talk": something from her chatter (may be a question).
  void talk() {
    _queue.clear();
    _show(lines.chatter());
  }

  // --- first-start tour ---------------------------------------------------------------
  void startTour() {
    final parts = [
      for (final s in Lines.tour)
        if (lines.has(s)) lines.pick(s),
    ];
    if (parts.isEmpty) return;
    _inTour = true;
    say(parts);
  }

  void skipTour() {
    _inTour = false;
    state.setTourDone();
    _queue.clear();
    sayFrom('tour_skipped');
  }

  // --- kisses ----------------------------------------------------------------------
  void kiss() {
    final now = DateTime.now();
    if (_lastKiss == null || now.difference(_lastKiss!) > Lines.kissReset) {
      _kisses = 0;
    }
    _kisses++;
    _lastKiss = now;
    buzz();
    sayFrom(Lines.kissSituation(_kisses));
  }

  // --- random chatter and quiet hours ------------------------------------------------
  static const _gaps = {
    Chatter.rarely: (20, 35),
    Chatter.sometimes: (8, 15),
    Chatter.often: (3, 6),
  };

  void _planChatter() {
    _chatterTimer?.cancel();
    final gap = _gaps[state.chatter];
    if (gap == null) return; // never
    final minutes = gap.$1 + _rng.nextInt(gap.$2 - gap.$1 + 1);
    _chatterTimer = Timer(Duration(minutes: minutes), () {
      if (!talking && !state.isQuietNow()) talk();
      _planChatter();
    });
  }

  void _checkQuiet() {
    final quiet = state.isQuietNow();
    if (quiet && !_wasQuiet && !talking) sayFrom('quiet_hours_start');
    _wasQuiet = quiet;
  }

  /// Settings changed (e.g. chatter frequency).
  void settingsChanged() => _planChatter();

  /// App went to the background: no chatter while nobody is looking.
  void pause() {
    _chatterTimer?.cancel();
    _quietCheck?.cancel();
  }

  /// A small tap feeling, only if the user turned vibrations on.
  void buzz() {
    if (state.vibrations) HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _chatterTimer?.cancel();
    _quietCheck?.cancel();
    super.dispose();
  }
}
