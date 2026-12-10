abstract interface class AppStoragePort {
  Future<void> saveJson(String key, Map<String, dynamic> data);

  Future<Map<String, dynamic>?> loadJson(String key);

  Future<void> exportFile({
    required String filename,
    required String content,
  });
}
