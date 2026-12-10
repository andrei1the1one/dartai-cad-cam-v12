import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';
import '../screens/app_shell.dart';

class CncAiStudioApp extends StatelessWidget {
  const CncAiStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLocaleController.instance,
      builder: (context, _) {
        final colorScheme = ColorScheme.fromSeed(
          seedColor: const Color(0xFF7655C8),
          brightness: Brightness.dark,
        );
        return MaterialApp(
          title: 'DartAi CaD/CaM',
          debugShowCheckedModeBanner: false,
          locale: Locale(AppLocaleController.instance.languageCode),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: colorScheme,
            scaffoldBackgroundColor: const Color(0xFF101116),
          ),
          home: const AppShell(),
        );
      },
    );
  }
}
