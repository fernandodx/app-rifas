
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class ImageHelper {
  static Future<String?> pickAndCompressImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final fileBytes = await pickedFile.readAsBytes();
      
      // Comprimir a imagem
      final compressedBytes = await FlutterImageCompress.compressWithList(
        fileBytes,
        minHeight: 600,
        minWidth: 800,
        quality: 80,
      );
      
      // Converter para Base64
      return base64Encode(compressedBytes);
    }
    return null;
  }

  static Uint8List decodeBase64Image(String base64String) {
    return base64Decode(base64String);
  }
}
