import 'package:joyjoy/brands/brands.dart';

abstract final class AppConstants {
  /// Nome da loja do build (`lib/brands/<marca>.dart` — ADR-0015).
  static String get storeName => currentBrand.storeName;
}
