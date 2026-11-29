import 'package:joyjoy/brands/brand_config.dart';
import 'package:joyjoy/brands/joyjoy.dart';
import 'package:joyjoy/brands/maria_atelie.dart';

export 'package:joyjoy/brands/brand_config.dart';

/// Marca do build: `--dart-define=BRAND=<id>` (ADR-0015). Constante de
/// compilação — o dart2js/dart2wasm descartam as outras marcas.
const brandId = String.fromEnvironment('BRAND', defaultValue: 'joyjoy');

/// Todas as marcas registradas (os testes de contraste percorrem esta lista).
const allBrands = <BrandConfig>[joyjoyBrand, mariaAtelieBrand];

const BrandConfig? _selected = brandId == 'joyjoy'
    ? joyjoyBrand
    : brandId == 'maria-atelie'
    ? mariaAtelieBrand
    : null;

/// Marca do build. Se o `BRAND` for desconhecido, cai na JOYJOY só para
/// conseguir desenhar a tela de erro (`brandSetupError`).
BrandConfig get currentBrand => _selected ?? joyjoyBrand;

/// Arquivo gravado por `tool/brand/prepare.dart` dentro dos assets.
const preparedBrandAsset = 'assets/brand/brand_id.txt';

/// Mensagem de erro se o build estiver com a marca mal configurada, ou null.
/// [preparedId] é o conteúdo de [preparedBrandAsset] (null se não existir).
String? brandSetupError(String? preparedId, {String buildId = brandId}) {
  if (!allBrands.any((b) => b.id == buildId)) {
    final known = allBrands.map((b) => b.id).join(', ');
    return 'BRAND desconhecida: "$buildId". Use uma de: $known.';
  }
  final prepared = preparedId?.trim();
  if (prepared == null || prepared.isEmpty) {
    return 'Arquivos da marca não preparados. Rode: '
        'dart run tool/brand/prepare.dart $buildId';
  }
  if (prepared != buildId) {
    return 'Os arquivos preparados são da marca "$prepared", mas o build é '
        '"$buildId". Rode: dart run tool/brand/prepare.dart $buildId';
  }
  return null;
}
