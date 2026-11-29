import 'package:flutter/material.dart';
import 'package:joyjoy/brands/brands.dart';

/// Paleta (`ColorScheme`) da marca do build (ADR-0009, ADR-0015).
/// Os valores ficam em `lib/brands/<marca>.dart`. **Nenhuma cor hardcoded
/// fora de lá.**
///
/// Regra de acessibilidade: pastéis vão em superfícies/containers; texto e
/// botões usam as variações escuras ("on"), com contraste ≥ 4.5:1.
abstract final class AppPalette {
  static ColorScheme get lightScheme => currentBrand.lightScheme;
  static ColorScheme get darkScheme => currentBrand.darkScheme;
}

/// Cores da marca que não existem no `ColorScheme` do Material 3.
///
/// Acesso: `context.appColors.lavender`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brand,
    required this.mint,
    required this.onMint,
    required this.lavender,
    required this.onLavender,
    required this.peach,
    required this.onPeach,
    required this.whatsapp,
    required this.onWhatsapp,
  });

  /// Laranja exato do logo. Só para elementos gráficos (faixas, ícones,
  /// detalhes): contraste ~3:1 não serve para texto normal — use `primary`.
  final Color brand;

  /// "Em estoque" / sucesso.
  final Color mint;
  final Color onMint;

  /// Banners e ilustrações.
  final Color lavender;
  final Color onLavender;

  /// Avisos e "Últimas unidades".
  final Color peach;
  final Color onPeach;

  /// Botão do WhatsApp. Tom escuro do verde da marca para o ícone branco
  /// ter contraste ≥ 3:1 (elemento gráfico grande).
  final Color whatsapp;
  final Color onWhatsapp;

  /// Cores extras da marca do build (`lib/brands/<marca>.dart`).
  static AppColors get light => currentBrand.lightColors;
  static AppColors get dark => currentBrand.darkColors;

  @override
  AppColors copyWith({
    Color? brand,
    Color? mint,
    Color? onMint,
    Color? lavender,
    Color? onLavender,
    Color? peach,
    Color? onPeach,
    Color? whatsapp,
    Color? onWhatsapp,
  }) => AppColors(
    brand: brand ?? this.brand,
    mint: mint ?? this.mint,
    onMint: onMint ?? this.onMint,
    lavender: lavender ?? this.lavender,
    onLavender: onLavender ?? this.onLavender,
    peach: peach ?? this.peach,
    onPeach: onPeach ?? this.onPeach,
    whatsapp: whatsapp ?? this.whatsapp,
    onWhatsapp: onWhatsapp ?? this.onWhatsapp,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      brand: Color.lerp(brand, other.brand, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      onMint: Color.lerp(onMint, other.onMint, t)!,
      lavender: Color.lerp(lavender, other.lavender, t)!,
      onLavender: Color.lerp(onLavender, other.onLavender, t)!,
      peach: Color.lerp(peach, other.peach, t)!,
      onPeach: Color.lerp(onPeach, other.onPeach, t)!,
      whatsapp: Color.lerp(whatsapp, other.whatsapp, t)!,
      onWhatsapp: Color.lerp(onWhatsapp, other.onWhatsapp, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
