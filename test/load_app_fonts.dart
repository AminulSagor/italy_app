import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Widget tests use a wide placeholder font by default. Layout checks need the
/// fonts that learners actually see.
Future<void> loadAppFonts() async {
  for (final String family in <String>['PlusJakartaSans', 'NotoSansBengali']) {
    final FontLoader loader = FontLoader(family);
    for (final String weight in <String>[
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      final Uint8List bytes = File(
        'assets/fonts/$family-$weight.ttf',
      ).readAsBytesSync();
      loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}
