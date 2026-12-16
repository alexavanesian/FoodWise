import 'package:flutter/foundation.dart' show kIsWeb;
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
  late String language =
      widget.prefs.getString('language') ?? (kIsWeb ? 'en' : 'hy');
  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xff14684c),
      primary: const Color(0xff126347),
      primaryContainer: const Color(0xffcef1dc),
      surface: const Color(0xfff5f8f4),
    );
    const size = Size(0, 50);
    return MaterialApp(
      title: 'FoodWise',
      debugShowCheckedModeBanner: false,
      locale: Locale(language),
      supportedLocales: const [Locale('hy'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colors,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: size),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(minimumSize: size),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colors.surfaceContainerLowest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: Dashboard(
        widget.prefs,
        (value) => setState(() => language = value),
      ),
    );
  }
}
