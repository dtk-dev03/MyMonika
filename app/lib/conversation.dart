// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'lines.dart';
import 'services/widget_bridge.dart';

/// Runs Monika's talking, like in MAS:
/// - she greets once when the app opens,
/// - when she has finished, the textbox hides and she just sits there,
/// - tapping only continues if she has more to say,
/// - now and then she says something by herself (Random chatter),
///   but never during quiet hours.
class Conversation extends ChangeNotifier {
  Conversation(this.state, this.lines);

  final AppState state;
  final Lines lines;
  final _queue = <String>[];
  final _rng = Random();
  Timer? _chatterTimer;

  String? _current;

  /// The line on screen, or null when the textbox is hidden.
  String? get current => _current;
  bool get talking => _current != null;
  bool get hasMore => _queue.isNotEmpty;

  /// Called when the app opens or comes back to the front.
  void greet({required bool firstStart}) {
    final situation = lines.openingSituation(firstStart: firstStart);
    say([lines.pick(situation)]);
    state.markOpened();
    _planChatter();
  }

  /// Show one or more lines in a row.
  void say(List<String> parts) {
    if (parts.isEmpty) return;
    _queue
      ..clear()
      ..addAll(parts.skip(1));
    _show(parts.first);
  }

  void sayFrom(String situation) => say([lines.pick(situation)]);

  void _show(String line) {
    _current = line;
    state.addToHistory(line);
    WidgetBridge.update(line: line, sky: state.currentSky);
    notifyListeners();
  }

  /// The user tapped the finished textbox: next part, or hide the box.
  void next() {
    if (_queue.isNotEmpty) {
      _show(_queue.removeAt(0));
    } else {
      _current = null;
      notifyListeners();
    }
  }

  /// "Talk" button: something to chat about.
  void talk() => sayFrom(_chatterSituation());

  String _chatterSituation() {
    if (lines.has('random_chatter')) return 'random_chatter';
    // Until Timo's chatter lines exist, use the everyday ones.
    const pool = ['drink_water', 'study_break'];
    return pool[_rng.nextInt(pool.length)];
  }

  // --- random chatter --------------------------------------------------------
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
      if (!talking && !state.isQuietNow()) sayFrom(_chatterSituation());
      _planChatter();
    });
  }

  /// Settings changed (e.g. chatter frequency).
  void settingsChanged() => _planChatter();

  /// App went to the background: no chatter while nobody is looking.
  void pause() => _chatterTimer?.cancel();

  /// A small tap feeling, only if the user turned vibrations on.
  void buzz() {
    if (state.vibrations) HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _chatterTimer?.cancel();
    super.dispose();
  }
}
