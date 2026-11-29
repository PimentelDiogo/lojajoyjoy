import 'package:flutter/material.dart';
import 'package:joyjoy/brands/brand_config.dart';
import 'package:joyjoy/core/theme/app_colors.dart';

/// Maria Ateliê: **paleta provisória** para validar o flavor (ADR-0015).
/// Verde escuro (principal), verde claro (containers/Feminino) e amarelo
/// dourado (Masculino e gráficos). Trocar quando a marca real chegar.
const mariaAtelieBrand = BrandConfig(
  id: 'maria-atelie',
  storeName: 'Maria Ateliê',
  lightScheme: ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2E6B3F), // verde escuro
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD5EDD3), // verde claro
    onPrimaryContainer: Color(0xFF173A1F),
    secondary: Color(0xFF7A5E0F), // dourado escurecido p/ AA
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF6E7B8), // dourado pastel — Masculino
    onSecondaryContainer: Color(0xFF4A3A08),
    tertiary: Color(0xFF3F7A3A),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFE1F2DC), // verde claro — Feminino
    onTertiaryContainer: Color(0xFF22401F),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFF7F8F0), // off-white esverdeado
    onSurface: Color(0xFF1F2A20),
    onSurfaceVariant: Color(0xFF55604F),
    surfaceContainerLowest: Color(0xFFFFFFFF), // cards
    surfaceContainerLow: Color(0xFFF1F4E9),
    surfaceContainer: Color(0xFFECF0E3),
    surfaceContainerHigh: Color(0xFFE6EBDC),
    surfaceContainerHighest: Color(0xFFE0E6D5),
    outline: Color(0xFF7F8A78),
    outlineVariant: Color(0xFFD4DCC9),
    inverseSurface: Color(0xFF1F2A20),
    onInverseSurface: Color(0xFFF7F8F0),
    inversePrimary: Color(0xFF9FD3A3),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  ),
  darkScheme: ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF9FD3A3),
    onPrimary: Color(0xFF0C3815),
    primaryContainer: Color(0xFF235230),
    onPrimaryContainer: Color(0xFFC8EFC9),
    secondary: Color(0xFFE6C766),
    onSecondary: Color(0xFF3A2D00),
    secondaryContainer: Color(0xFF4D3D0E),
    onSecondaryContainer: Color(0xFFF6E7B8),
    tertiary: Color(0xFFB5DDB0),
    onTertiary: Color(0xFF163314),
    tertiaryContainer: Color(0xFF2C4A29),
    onTertiaryContainer: Color(0xFFD7F0D2),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF141A15),
    onSurface: Color(0xFFE4EBE1),
    onSurfaceVariant: Color(0xFFB6C2B1),
    surfaceContainerLowest: Color(0xFF0F1410),
    surfaceContainerLow: Color(0xFF1A211B),
    surfaceContainer: Color(0xFF1E2620), // cards
    surfaceContainerHigh: Color(0xFF283029),
    surfaceContainerHighest: Color(0xFF323A33),
    outline: Color(0xFF879283),
    outlineVariant: Color(0xFF3E473D),
    inverseSurface: Color(0xFFE4EBE1),
    onInverseSurface: Color(0xFF1F2A20),
    inversePrimary: Color(0xFF2E6B3F),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  ),
  lightColors: AppColors(
    brand: Color(0xFFA8831A), // dourado (gráficos, ≥ 3:1 no fundo)
    mint: Color(0xFFD4F0E2),
    onMint: Color(0xFF1B4334),
    lavender: Color(0xFFE6D9F0),
    onLavender: Color(0xFF3A2E28),
    peach: Color(0xFFFFE5CC),
    onPeach: Color(0xFF5A3A1A),
    whatsapp: Color(0xFF128C7E),
    onWhatsapp: Color(0xFFFFFFFF),
  ),
  darkColors: AppColors(
    brand: Color(0xFFD4AF37),
    mint: Color(0xFF21413A),
    onMint: Color(0xFFD4F0E2),
    lavender: Color(0xFF3A3048),
    onLavender: Color(0xFFEDE7F0),
    peach: Color(0xFF4A3626),
    onPeach: Color(0xFFFFE5CC),
    whatsapp: Color(0xFF128C7E),
    onWhatsapp: Color(0xFFFFFFFF),
  ),
);
