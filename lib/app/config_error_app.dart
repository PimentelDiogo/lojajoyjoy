import 'package:flutter/material.dart';
import 'package:joyjoy/core/theme/app_theme.dart';
import 'package:joyjoy/core/widgets/feedback_states.dart';

/// Mostrada quando o build foi mal configurado: sem `--dart-define-from-file`
/// ou com a marca errada (só acontece em desenvolvimento ou num deploy mal
/// configurado).
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({required this.message, super.key});

  ConfigErrorApp.missingKeys(List<String> missingKeys, {super.key})
    : message =
          'Faltando: ${missingKeys.join(', ')}.\n'
          'Rode com --dart-define-from-file=env/local.json';

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: Scaffold(
      body: ErrorState(title: 'Configuração ausente', message: message),
    ),
  );
}
