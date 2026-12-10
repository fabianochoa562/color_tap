import 'dart:async';
import 'dart:convert';

import 'package:flutter_chip_template/features/storage/domain/app_storage_port.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final Provider<AppStoragePort> appStorageProvider = Provider<AppStoragePort>((
  Ref ref,
) {
  throw UnimplementedError(
    'appStorageProvider must be overridden at the Composition Root.',
  );
});

final NotifierProvider<CounterNoteNotifier, int> counterNoteProvider =
    NotifierProvider<CounterNoteNotifier, int>(CounterNoteNotifier.new);

class CounterNoteNotifier extends Notifier<int> {
  static const String _storageKey = 'starter_counter_v1';

  @override
  int build() => 0;

  Future<void> loadSaved() async {
    final AppStoragePort storage = ref.read(appStorageProvider);
    final Map<String, dynamic>? saved = await storage.loadJson(_storageKey);
    final Object? count = saved?['count'];
    if (count is int) {
      state = count;
    }
  }

  Future<void> incrementAndSave() async {
    state = state + 1;
    final AppStoragePort storage = ref.read(appStorageProvider);
    await storage.saveJson(_storageKey, <String, dynamic>{'count': state});
  }

  Future<void> exportSnapshot() async {
    final AppStoragePort storage = ref.read(appStorageProvider);
    await storage.exportFile(
      filename: 'snapshot.json',
      content: jsonEncode(<String, dynamic>{'count': state}),
    );
  }
}

class StarterHomeScreen extends ConsumerStatefulWidget {
  const StarterHomeScreen({super.key});

  @override
  ConsumerState<StarterHomeScreen> createState() => _StarterHomeScreenState();
}

class _StarterHomeScreenState extends ConsumerState<StarterHomeScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>.microtask(
        () => ref.read(counterNoteProvider.notifier).loadSaved(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = ref.watch(counterNoteProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chip Starter'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Export JSON',
            onPressed: () async {
              await ref.read(counterNoteProvider.notifier).exportSnapshot();
            },
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    'Saved Count: $count',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async {
                      await ref
                          .read(counterNoteProvider.notifier)
                          .incrementAndSave();
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Increment & Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
