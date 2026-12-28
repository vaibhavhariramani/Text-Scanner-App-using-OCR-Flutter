import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// The alphabets the app can read. Both models ship inside the app.
enum ScanLanguage {
  latin('English and other Latin'),
  devanagari('Hindi (Devanagari)');

  const ScanLanguage(this.label);
  final String label;
}

/// Turns a photo into text. Behind an interface so tests can replace it.
abstract class TextReader {
  Future<String> read(String imagePath, ScanLanguage language);
}

/// Reads text with ML Kit, entirely on the device.
class MlKitReader implements TextReader {
  @override
  Future<String> read(String imagePath, ScanLanguage language) async {
    final recognizer = TextRecognizer(
      script: switch (language) {
        ScanLanguage.latin => TextRecognitionScript.latin,
        ScanLanguage.devanagari => TextRecognitionScript.devanagiri,
      },
    );
    try {
      final result =
          await recognizer.processImage(InputImage.fromFilePath(imagePath));
      return result.blocks.map((b) => b.text).join('\n\n').trim();
    } finally {
      await recognizer.close();
    }
  }
}
