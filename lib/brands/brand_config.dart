import 'package:flutter/material.dart';
import 'package:joyjoy/core/theme/app_colors.dart';

/// Identidade visual de um cliente (ADR-0015). Uma instância `const` por
/// marca em `lib/brands/<marca>.dart`; a do build vem de `currentBrand`.
///
/// Só a parte **Dart** da marca. Nome no HTML, ícones, og-image e cores do
/// splash ficam em `brands/<marca>/` e são aplicados por
/// `dart run tool/brand/prepare.dart <marca>`.
@immutable
final class BrandConfig {
  const BrandConfig({
    required this.id,
    required this.storeName,
    required this.lightScheme,
    required this.darkScheme,
    required this.lightColors,
    required this.darkColors,
  });

  /// Igual ao `--dart-define=BRAND=<id>` e à pasta `brands/<id>/`.
  final String id;

  /// Nome mostrado no wordmark, título da aba e rodapé.
  final String storeName;

  final ColorScheme lightScheme;
  final ColorScheme darkScheme;
  final AppColors lightColors;
  final AppColors darkColors;
}
