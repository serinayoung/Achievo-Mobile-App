import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TextScanService {
  final ImagePicker _picker = ImagePicker();

  /// Launches the device camera to capture an image.
  /// Returns a [File] if successful, otherwise null.
  Future<File?> captureImageFromCamera() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      print("Camera error: $e");
    }
    return null;
  }

  /// Recognizes and extracts text from the given [imageFile].
  /// Returns the extracted text as a [String], or null if recognition fails.
  Future<String?> scanTextFromImage(File imageFile) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } catch (e) {
      print("Text recognition error: $e");
      return null;
    } finally {
      await textRecognizer.close();
    }
  }

  /// Static helper method to recognize text from an image [File].
  /// Returns recognized text or null if failed.
  static Future<String?> scanTextFromFile(File imageFile) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } catch (e) {
      print("Text recognition error (static): $e");
      return null;
    } finally {
      await textRecognizer.close();
    }
  }

  /// Captures an image from the camera and performs text recognition on it.
  /// Returns the recognized text or null if capture or recognition fails.
  Future<String?> scanText() async {
    final imageFile = await captureImageFromCamera();
    if (imageFile != null) {
      return await scanTextFromImage(imageFile);
    } else {
      print("No image captured.");
      return null;
    }
  }
}
