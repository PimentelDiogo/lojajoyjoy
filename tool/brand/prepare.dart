// Prepara os arquivos estáticos de uma marca antes do `flutter run/build` (ADR-0015).
//
//   dart run tool/brand/prepare.dart <marca>        ex.: joyjoy, maria-atelie
//
// 1. valida brands/<marca>/brand.json;
// 2. copia brands/<marca>/assets/* → assets/brand/ e brands/<marca>/web/* → web/;
// 3. gera web/index.html e web/manifest.json a partir de tool/brand/templates/;
// 4. grava assets/brand/brand_id.txt (o app confere com o --dart-define=BRAND).
//
// Tudo o que é gerado está no .gitignore. Rode da raiz do repositório.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

const _colorKeys = [
  'backgroundLight',
  'backgroundDark',
  'foregroundLight',
  'foregroundDark',
  'accent',
  'accent2',
  'accent3',
];

/// Arquivos que toda marca precisa ter (o teste `brands_test.dart` confere).
const requiredBrandFiles = [
  'brand.json',
  'assets/logo.png',
  'web/favicon.png',
  'web/icons/Icon-192.png',
  'web/icons/Icon-512.png',
  'web/icons/Icon-maskable-192.png',
  'web/icons/Icon-maskable-512.png',
  'web/icons/apple-touch-icon.png',
  'web/icons/og-image.png',
];

void main(List<String> args) {
  if (args.length != 1) _fail('Uso: dart run tool/brand/prepare.dart <marca>');
  final id = args.single;
  final brandDir = Directory('brands/$id');
  if (!brandDir.existsSync()) {
    final known = Directory('brands')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.split(RegExp(r'[\\/]')).last)
        .join(', ');
    _fail('Marca "$id" não existe em brands/. Conhecidas: $known');
  }

  for (final file in requiredBrandFiles) {
    if (!File('${brandDir.path}/$file').existsSync()) {
      _fail('Falta brands/$id/$file');
    }
  }

  final brand = _readBrand(id);

  // assets/brand/: limpa (menos o .gitkeep) para não sobrar arquivo de outra marca.
  final assetsOut = Directory('assets/brand')..createSync(recursive: true);
  for (final entity in assetsOut.listSync()) {
    if (!entity.path.endsWith('.gitkeep')) entity.deleteSync(recursive: true);
  }
  _copyTree(Directory('${brandDir.path}/assets'), assetsOut);
  File('assets/brand/brand_id.txt').writeAsStringSync('$id\n');

  final iconsOut = Directory('web/icons');
  if (iconsOut.existsSync()) iconsOut.deleteSync(recursive: true);
  _copyTree(Directory('${brandDir.path}/web'), Directory('web'));

  final colors = brand['colors']! as Map<String, Object?>;
  final html = <String, String>{
    '__BRAND_NAME__': _html(brand['name']! as String),
    '__BRAND_DESCRIPTION__': _html(brand['description']! as String),
    for (final key in _colorKeys)
      '__COLOR_${_snake(key)}__': colors[key]! as String,
  };
  _render('tool/brand/templates/index.html', 'web/index.html', html);

  // No JSON o valor vai codificado (aspas, acentos), substituindo "__X__" inteiro.
  final json = <String, String>{
    '"__BRAND_NAME__"': jsonEncode(brand['name']),
    '"__BRAND_SHORT_NAME__"': jsonEncode(brand['shortName']),
    '"__BRAND_DESCRIPTION__"': jsonEncode(brand['description']),
    '"__COLOR_BACKGROUND_LIGHT__"': jsonEncode(colors['backgroundLight']),
  };
  _render('tool/brand/templates/manifest.json', 'web/manifest.json', json);

  print(
    'Marca "$id" preparada (assets/brand/, web/index.html, web/manifest.json, web/icons/).',
  );
  print('Rode o app com --dart-define=BRAND=$id');
}

Map<String, Object?> _readBrand(String id) {
  final Object? decoded;
  try {
    decoded = jsonDecode(File('brands/$id/brand.json').readAsStringSync());
  } on FormatException catch (e) {
    _fail('brands/$id/brand.json inválido: ${e.message}');
  }
  if (decoded is! Map<String, Object?>) {
    _fail('brand.json precisa ser um objeto');
  }
  if (decoded['id'] != id) _fail('brand.json: "id" deve ser "$id"');
  for (final key in ['name', 'shortName', 'description']) {
    final value = decoded[key];
    if (value is! String || value.trim().isEmpty) {
      _fail('brand.json: falta "$key"');
    }
  }
  final colors = decoded['colors'];
  if (colors is! Map<String, Object?>) _fail('brand.json: falta "colors"');
  final hex = RegExp(r'^#[0-9A-Fa-f]{6}$');
  for (final key in _colorKeys) {
    final value = colors[key];
    if (value is! String || !hex.hasMatch(value)) {
      _fail('brand.json: colors.$key deve ser #RRGGBB (veio: $value)');
    }
  }
  return decoded;
}

void _render(String templatePath, String outPath, Map<String, String> values) {
  var out = File(templatePath).readAsStringSync();
  values.forEach((marker, value) => out = out.replaceAll(marker, value));
  final leftover = RegExp('__(BRAND|COLOR)_[A-Z0-9_]+__').firstMatch(out);
  if (leftover != null) _fail('Sobrou ${leftover[0]} em $outPath');
  File(outPath).writeAsStringSync(out);
}

void _copyTree(Directory from, Directory to) {
  for (final entity in from.listSync(recursive: true)) {
    if (entity is! File) continue;
    final relative = entity.path.substring(from.path.length + 1);
    final target = File('${to.path}/$relative')
      ..parent.createSync(recursive: true);
    entity.copySync(target.path);
  }
}

String _html(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String _snake(String camel) => camel
    .replaceAllMapped(RegExp('([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
    .toUpperCase();

Never _fail(String message) {
  stderr.writeln('prepare: $message');
  exit(1);
}
