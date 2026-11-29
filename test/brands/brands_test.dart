import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:joyjoy/brands/brands.dart';

import '../../tool/brand/prepare.dart' show requiredBrandFiles;

/// ADR-0015: toda marca em `lib/brands/` tem a pasta `brands/<id>/` completa,
/// e toda pasta em `brands/` está registrada em `allBrands`.
void main() {
  test('ids das marcas são únicos', () {
    final ids = allBrands.map((b) => b.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('toda pasta em brands/ está registrada em allBrands', () {
    final folders = Directory('brands')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.split(RegExp(r'[\\/]')).last)
        .toSet();
    expect(folders, allBrands.map((b) => b.id).toSet());
  });

  for (final brand in allBrands) {
    group('marca ${brand.id}', () {
      for (final file in requiredBrandFiles) {
        test('tem brands/${brand.id}/$file', () {
          expect(File('brands/${brand.id}/$file').existsSync(), isTrue);
        });
      }

      test('brand.json tem o mesmo id e nome do BrandConfig', () {
        final json =
            jsonDecode(File('brands/${brand.id}/brand.json').readAsStringSync())
                as Map<String, Object?>;
        expect(json['id'], brand.id);
        expect(json['name'], brand.storeName);
      });
    });
  }

  group('brandSetupError', () {
    test('ok quando os arquivos preparados são da marca do build', () {
      expect(brandSetupError('joyjoy\n'), isNull);
      expect(brandSetupError('maria-atelie', buildId: 'maria-atelie'), isNull);
    });

    test('erro quando o BRAND é desconhecido', () {
      expect(
        brandSetupError('joyjoy', buildId: 'outra'),
        contains('BRAND desconhecida'),
      );
    });

    test('erro quando não houve prepare', () {
      expect(
        brandSetupError(null),
        contains('prepare.dart joyjoy'),
      );
    });

    test('erro quando o prepare foi de outra marca', () {
      expect(
        brandSetupError('joyjoy', buildId: 'maria-atelie'),
        allOf(contains('"joyjoy"'), contains('"maria-atelie"')),
      );
    });
  });
}
