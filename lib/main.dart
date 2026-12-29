import "package:flutter/foundation.dart";
import 'package:material_ui/material_ui.dart' hide Ink;
import 'package:http/http.dart' as http;

import 'features/contrast/data/mobilelab.dart';
import 'features/contrast/domain/ink.dart';
import 'features/contrast/presentation/studio.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const custom = String.fromEnvironment('MOBILELAB_URL');
  runApp(
    TintaApp(
      repository: MobileLab(
        http.Client(),
        custom.isNotEmpty
            ? custom
            : defaultTargetPlatform == TargetPlatform.android
            ? 'http://10.0.2.2:4566'
            : 'http://127.0.0.1:4566',
      ),
    ),
  );
}

class TintaApp extends StatelessWidget {
  const TintaApp({required this.repository, super.key});
  final SampleRepository repository;
  @override
  Widget build(BuildContext context) {
    const violet = Color(0xff5233B1), fog = Color(0xffF5F4F9);
    return MaterialApp(
      title: 'Tinta Clara',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: fog,
        colorScheme: ColorScheme.fromSeed(seedColor: violet).copyWith(
          primary: violet,
          surface: fog,
          onSurface: const Color(0xff201B31),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: fog,
          centerTitle: false,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 54),
            textStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
              fontSize: 16,
            ),
          ),
        ),
      ),
      home: Studio(repository: repository),
    );
  }
}
