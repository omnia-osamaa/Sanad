import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Reads printed Latin-script text from an image, fully on-device.
class OcrService {
  Future<String> read(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(imagePath),
      );
      return result.text.trim();
    } finally {
      await recognizer.close();
    }
  }
}
