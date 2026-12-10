import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter_chip_template/features/storage/domain/app_storage_port.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web/web.dart' as web;

AppStoragePort createPlatformStorageAdapter() => WebAppStorageAdapter();

class WebAppStorageAdapter implements AppStoragePort {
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
    final JSArray<web.BlobPart> parts = <web.BlobPart>[content.toJS].toJS;
    final web.Blob blob = web.Blob(
      parts,
      web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
    );
    final String url = web.URL.createObjectURL(blob);
    final web.HTMLAnchorElement anchor =
        web.document.createElement('a') as web.HTMLAnchorElement
          ..href = url
          ..download = filename
          ..style.display = 'none';

    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }
}
