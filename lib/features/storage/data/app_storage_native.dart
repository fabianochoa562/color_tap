import 'dart:convert';
import 'dart:io';

import 'package:flutter_chip_template/features/storage/domain/app_storage_port.dart';
import 'package:shared_preferences/shared_preferences.dart';

AppStoragePort createPlatformStorageAdapter() => NativeAppStorageAdapter();

class NativeAppStorageAdapter implements AppStoragePort {
  @override
  Future<void> saveJson(String key, Map<String, dynamic> data) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  @override
  Future<Map<String, dynamic>?> loadJson(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(key);
    if (raw == null) {
      return null;
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  }

  @override
  Future<void> exportFile({
    required String filename,
    required String content,
  }) async {
    final String sanitized =
        filename.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final File outFile = File('${Directory.systemTemp.path}/$sanitized');
    await outFile.writeAsString(content, flush: true);
  }
}
