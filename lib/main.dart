import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'data/database.dart';
import 'services/cart_service.dart';
import 'screens/login_screen.dart';
import 'screens/welcome_screen.dart';
import 'widgets/brand.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Object? initError;
  try {
    await AppDatabase.instance.database;
  } catch (e) {
    initError = e;
  }
  runApp(RoyalScentsApp(initError: initError));
}

class RoyalScentsApp extends StatelessWidget {
  const RoyalScentsApp({super.key, this.initError});
  final Object? initError;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CartService(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Royal Scents',
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: emerald,
            brightness: Brightness.dark,
          ).copyWith(
            primary: mint,
            onPrimary: ivory,
            secondaryContainer: mint,
            onSecondaryContainer: ivory,
            surface: night,
            onSurface: ivory,
            onSurfaceVariant: muted,
            surfaceContainerLow: emeraldDark,
            surfaceContainer: surface,
            surfaceContainerHigh: surface,
            surfaceContainerHighest: softGreen,
            outline: const Color(0xff7d8a84),
            outlineVariant: const Color(0xff47524d),
          ),
          scaffoldBackgroundColor: night,
          canvasColor: surface,
          appBarTheme: const AppBarTheme(
            backgroundColor: night,
            foregroundColor: gold,
            centerTitle: true,
            scrolledUnderElevation: 0,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: gold),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            floatingLabelStyle: TextStyle(color: gold),
          ),
          fontFamily: 'Tajawal',
        ),
        home: initError == null
            ? const WelcomeScreen()
            : _DbInitErrorScreen(error: initError!),
      ),
    );
  }
}

class _DbInitErrorScreen extends StatelessWidget {
  const _DbInitErrorScreen({required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تنبيه تهيئة قاعدة البيانات')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 52, color: Colors.redAccent),
              const SizedBox(height: 14),
              const Text(
                'تعذر تهيئة قاعدة البيانات المحلية على هذه المنصة',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                '$error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () async {
                  try {
                    await AppDatabase.instance.database;
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    }
                  } catch (_) {}
                },
                child: const Text('إعادة المحاولة والدخول'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
