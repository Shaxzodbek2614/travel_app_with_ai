import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:loyiha/core/constants.dart';
import 'package:loyiha/core/theme.dart';
import 'package:loyiha/data/services/local_storage_service.dart';
import 'package:loyiha/providers/theme_provider.dart';
import 'package:loyiha/routes/app_router.dart';

/// Application entry point.
///
/// Initializes all required services before launching the widget tree:
/// 1. Flutter engine bindings
/// 2. Supabase client (auth, database, storage)
/// 3. SharedPreferences via LocalStorageService (theme, recent searches)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConstants.supabaseUrl,anonKey: AppConstants.supabaseAnonKey,
    //publishableKey: AppConstants.supabaseAnonKey,
  );

  await LocalStorageService.init();

  runApp(const ProviderScope(child: TravelApp()));
}

/// Root widget of the Wanderlust travel app.
///
/// Uses [ConsumerWidget] to reactively read the current [ThemeMode]
/// and [GoRouter] configuration from Riverpod providers.
class TravelApp extends ConsumerWidget {
  const TravelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Wanderlust',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
