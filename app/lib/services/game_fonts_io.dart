// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:path_provider/path_provider.dart';

import '../build_info.dart';
import '../theme.dart';

/// Picks the fonts the app uses:
/// - the game's own fonts, if they were taken from the user's Monika pack;
/// - otherwise free lookalikes in the testing build;
/// - otherwise the phone's own font.
class GameFonts {
  /// Pack file name -> role, as written by the exporter.
  static const _roles = {
    'RifficFree-Bold.ttf': 'title',
    'Aller_Rg.ttf': 'text',
    'Halogen.ttf': 'hand',
  };

  static Future<Directory> _dir() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/game_fonts');
  }

  /// Call once at start-up, before the first frame.
  static Future<void> init() async {
    MmFonts.title = kTesting ? 'MmTitle' : null;
    MmFonts.text = kTesting ? 'MmText' : null;
    MmFonts.hand = kTesting ? 'MmHand' : null;
    await _loadSaved();
  }

  static Future<bool> get haveGameFonts async {
    final d = await _dir();
    return d.existsSync() && d.listSync().any((f) => f.path.endsWith('.ttf'));
  }

  static Future<void> _loadSaved() async {
    final d = await _dir();
    if (!d.existsSync()) return;
    for (final e in _roles.entries) {
      final f = File('${d.path}/${e.key}');
      if (!f.existsSync()) continue;
      final family = 'Game_${e.value}';
      final loader = FontLoader(family)
        ..addFont(f.readAsBytes().then((b) => ByteData.sublistView(b)));
      await loader.load();
      switch (e.value) {
        case 'title':
          MmFonts.title = family;
        case 'text':
          MmFonts.text = family;
        case 'hand':
          MmFonts.hand = family;
      }
    }
  }

  /// Copies the game fonts out of a Monika pack (.zip made by the
  /// exporter). Only the fonts are read; nothing else from the pack is
  /// used or kept. Returns how many fonts were found.
  static Future<int> importFromPack(String zipPath) async {
    final input = InputFileStream(zipPath);
    try {
      final archive = ZipDecoder().decodeStream(input);
      final d = await _dir();
      await d.create(recursive: true);
      var found = 0;
      for (final file in archive.files) {
        final name = file.name.split('/').last;
        if (!file.isFile ||
            !file.name.startsWith('assets/fonts/') ||
            !_roles.containsKey(name)) {
          continue;
        }
        await File('${d.path}/$name').writeAsBytes(file.content as List<int>);
        found++;
      }
      if (found > 0) await _loadSaved();
      return found;
    } finally {
      await input.close();
    }
  }

  /// Copies game fonts the user picked one by one (e.g. from an unzipped
  /// pack's assets/fonts folder). Returns how many were recognised.
  static Future<int> importFontFiles(List<String> paths) async {
    final d = await _dir();
    await d.create(recursive: true);
    var found = 0;
    for (final p in paths) {
      final name = p.split(RegExp(r'[\\/]')).last;
      if (!_roles.containsKey(name)) continue;
      await File(p).copy('${d.path}/$name');
      found++;
    }
    if (found > 0) await _loadSaved();
    return found;
  }

  /// Forget the game fonts and go back to the default fonts.
  static Future<void> reset() async {
    final d = await _dir();
    if (d.existsSync()) await d.delete(recursive: true);
    await init();
  }
}
