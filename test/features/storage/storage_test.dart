import 'package:flutter_chip_template/features/storage/domain/app_storage_port.dart';
import 'package:flutter_chip_template/features/storage/presentation/storage_providers.dart';
import 'package:flutter_chip_template/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAppStorageAdapter implements AppStoragePort {
  final Map<String, Map<String, dynamic>> store =
      <String, Map<String, dynamic>>{};
  final Map<String, String> exportedFiles = <String, String>{};

  @override
  Future<void> saveJson(String key, Map<String, dynamic> data) async {
    store[key] = Map<String, dynamic>.from(data);
  }

  @override
  Future<Map<String, dynamic>?> loadJson(String key) async {
    final Map<String, dynamic>? existing = store[key];
    if (existing == null) {
      return null;
    }
    return Map<String, dynamic>.from(existing);
  }

  @override
  Future<void> exportFile({
    required String filename,
    required String content,
  }) async {
    exportedFiles[filename] = content;
  }
}

void main() {
  group('StarterHomeScreen & AppStoragePort', () {
    testWidgets('loads initial count, increments, saves, and exports JSON', (
      WidgetTester tester,
    ) async {
      final FakeAppStorageAdapter fakeStorage = FakeAppStorageAdapter();
      await fakeStorage.saveJson(
        'starter_counter_v1',
        <String, dynamic>{'count': 2},
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appStorageProvider.overrideWithValue(fakeStorage),
          ],
          child: const ChipStarterApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Saved Count: 2'), findsOneWidget);

      await tester.tap(find.text('Increment & Save'));
      await tester.pumpAndSettle();

      expect(find.text('Saved Count: 3'), findsOneWidget);
      expect(fakeStorage.store['starter_counter_v1']?['count'], 3);

      await tester.tap(find.byTooltip('Export JSON'));
      await tester.pumpAndSettle();

      expect(fakeStorage.exportedFiles['snapshot.json'], '{"count":3}');
    });
  });
}
