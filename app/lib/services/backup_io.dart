// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Save and load a settings backup file chosen by the user.
class Backup {
  static bool get available => true;

  static Future<bool> save(String text) async {
    try {
      final path = await FilePicker.saveFile(
        fileName: 'MyMonika-backup.json',
        bytes: Uint8List.fromList(utf8.encode(text)),
      );
      return path != null;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> load() async {
    try {
      final picked = await FilePicker.pickFiles(type: FileType.any);
      if (picked.isEmpty || picked.single.path == null) return null;
      return await File(picked.single.path!).readAsString();
    } catch (_) {
      return null;
    }
  }
}
