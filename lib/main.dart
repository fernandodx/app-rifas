import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'services/auth_service.dart';
import 'services/firebase_service.dart';
import 'stores/auth_store.dart';
import 'stores/raffle_store.dart';
import 'stores/theme_store.dart';
import 'utils/router.dart';
import 'firebase_options.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final authService = AuthService();
  final firebaseService = FirebaseService();

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<FirebaseService>.value(value: firebaseService),
        Provider<AuthStore>(
          create: (_) => AuthStore(authService, firebaseService),
          lazy: false,
        ),
        Provider<RaffleStore>(
          create: (_) => RaffleStore(firebaseService),
          lazy: false,
        ),
        ChangeNotifierProvider<ThemeStore>(
          create: (_) => ThemeStore(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primarySeedColor = Colors.indigo;

    final lightColorScheme = ColorScheme.fromSeed(
      seedColor: primarySeedColor,
      brightness: Brightness.light,
    );

    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: primarySeedColor,
      brightness: Brightness.dark,
    );

    final baseTextTheme = GoogleFonts.outfitTextTheme();
    final darkTextTheme = GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme);

    final inputDecorationThemeLight = InputDecorationTheme(
      filled: true,
      fillColor: lightColorScheme.surfaceContainerHighest.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );

    final inputDecorationThemeDark = InputDecorationTheme(
      filled: true,
      fillColor: darkColorScheme.surfaceContainerHighest.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );

    final elevatedButtonThemeLight = ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: lightColorScheme.onPrimary,
        backgroundColor: lightColorScheme.primary,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );

    final elevatedButtonThemeDark = ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: darkColorScheme.onPrimary,
        backgroundColor: darkColorScheme.primary,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );

    return Consumer<ThemeStore>(
      builder: (context, themeStore, child) {
        return MaterialApp.router(
          title: 'App de Rifas',
          debugShowCheckedModeBanner: false,
          themeMode: themeStore.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: lightColorScheme,
            textTheme: baseTextTheme,
            appBarTheme: AppBarTheme(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 4,
              titleTextStyle: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: lightColorScheme.primary,
              ),
              iconTheme: IconThemeData(color: lightColorScheme.onSurface),
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
            ),
            inputDecorationTheme: inputDecorationThemeLight,
            elevatedButtonTheme: elevatedButtonThemeLight,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: darkColorScheme,
            textTheme: darkTextTheme,
            appBarTheme: AppBarTheme(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 4,
              titleTextStyle: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: darkColorScheme.primary,
              ),
              iconTheme: IconThemeData(color: darkColorScheme.onSurface),
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
            ),
            inputDecorationTheme: inputDecorationThemeDark,
            elevatedButtonTheme: elevatedButtonThemeDark,
          ),
          routerConfig: appRouter,
        );
      },
    );
  }
}
