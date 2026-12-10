import 'package:flutter_chip_template/features/storage/data/app_storage_adapter.dart';
import 'package:flutter_chip_template/features/storage/domain/app_storage_port.dart';
import 'package:flutter_chip_template/features/storage/presentation/storage_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final GoRouter _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const StarterHomeScreen();
      },
    ),
  ],
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Composition Root: concrete platform adapter resolved once at startup
  final AppStoragePort storageAdapter = createPlatformStorageAdapter();

  runApp(
    ProviderScope(
      overrides: <Override>[
        appStorageProvider.overrideWithValue(storageAdapter),
      ],
      child: const ChipStarterApp(),
    ),
  );
}

class ChipStarterApp extends StatelessWidget {
  const ChipStarterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Chip Starter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      routerConfig: _router,
    );
  }
}
