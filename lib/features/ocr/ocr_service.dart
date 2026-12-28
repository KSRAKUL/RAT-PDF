import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

/// On-device text recognition. The Latin model ships inside the app.
abstract final class OcrService {
  static Future<String> recognize(Uint8List jpeg) async {
    final directory = await getTemporaryDirectory();
    final input = File('${directory.path}/ocr_input.jpg');
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      await input.writeAsBytes(jpeg);
      final result =
          await recognizer.processImage(InputImage.fromFilePath(input.path));
      return result.blocks.map((block) => block.text).join('\n\n');
    } finally {
      await recognizer.close();
      if (input.existsSync()) await input.delete();
    }
  }
}
