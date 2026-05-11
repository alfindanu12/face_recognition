import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

const String kDemoFaceAssetPath = 'assets/images/demo_face.jpg';

Future<Uint8List> loadDemoFaceBytes() async {
  final data = await rootBundle.load(kDemoFaceAssetPath);
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}
