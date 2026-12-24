import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the app's fonts for captures: Poppins, the Iconsax icons and
/// Material's icons. Without them, tests draw every letter as a box.
///
/// Packages are found through `.dart_tool/package_config.json`, so it works
/// wherever pub put them (a laptop, GitHub's machines).
Future<void> loadAppFonts() async {
  await _load('Poppins', [
    for (final weight in ['Light', 'Regular', 'Medium', 'Bold'])
      'assets/fonts/Poppins-$weight.ttf',
  ]);
  await _load('packages/iconsax/iconsax', [
    '${_packageRoot('iconsax')}/lib/assets/fonts/iconsax.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  await _load('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

Future<void> _load(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Where pub put [package].
String _packageRoot(String package) {
  final config = File('.dart_tool/package_config.json').absolute;
  final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  final packages = (json['packages'] as List).cast<Map<String, dynamic>>();
  final entry = packages.firstWhere((p) => p['name'] == package);
  return config.uri.resolve(entry['rootUri'] as String).toFilePath();
}
