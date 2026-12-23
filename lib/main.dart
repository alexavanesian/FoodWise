import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(FoodWise(prefs));
}

class FoodWise extends StatefulWidget {
  final SharedPreferences prefs;
  const FoodWise(this.prefs, {super.key});
  @override
  State<FoodWise> createState() => _FoodWiseState();
}

class _FoodWiseState extends State<FoodWise> {
  ThemeData theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final colors = ColorScheme.fromSeed(
      brightness: brightness,
      seedColor: const Color(0xff14684c),
      primary: dark ? const Color(0xff88dbb5) : const Color(0xff126347),
      primaryContainer: dark
          ? const Color(0xff164c3a)
          : const Color(0xffcef1dc),
      surface: dark ? const Color(0xff101915) : const Color(0xfff5f8f4),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
    );
    const size = Size(0, 48);
    return ThemeData(
      fontFamilyFallback: const ['FoodWiseArmenian'],
      colorScheme: colors,
      scaffoldBackgroundColor: dark
          ? colors.surface
          : colors.surfaceContainerLowest,
      appBarTheme: AppBarThemeData(
        backgroundColor: dark ? colors.primaryContainer : colors.primary,
        foregroundColor: dark ? colors.onPrimaryContainer : colors.onPrimary,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: size, shape: shape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: size, shape: shape),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = widget.prefs.getString('language') ?? 'hy';
    return MaterialApp(
      title: 'FoodWise',
      debugShowCheckedModeBanner: false,
      locale: Locale(language),
      supportedLocales: const [Locale('hy'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: widget.prefs.getBool('dark') == true
          ? ThemeMode.dark
          : ThemeMode.light,
      home: Dashboard(widget.prefs, () => setState(() {})),
    );
  }
}
