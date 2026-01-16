import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:super_app/core/error/exceptions.dart';

abstract class MediaService {
  Future<File?> pickImage({required ImageSource source});
  Future<File?> pickVideo({required ImageSource source});
  Future<List<File>> pickMultiImage();
}

class MediaServiceImpl implements MediaService {
  final ImagePicker _picker;

  MediaServiceImpl({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  @override
  Future<File?> pickImage({required ImageSource source}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70, // Optimizasyon
        maxWidth: 1024,
      );

      if (pickedFile == null) return null;
      return File(pickedFile.path);
    } catch (e) {
      // Burada loglama yapabilirsiniz
      throw  ServerException(message: "Resim seçilirken bir hata oluştu.");
    }
  }

  @override
  Future<File?> pickVideo({required ImageSource source}) async {
    try {
      final XFile? pickedFile = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(minutes: 2), // Örnek sınırlama
      );

      if (pickedFile == null) return null;
      return File(pickedFile.path);
    } catch (e) {
      throw ServerException(message: "Video seçilirken bir hata oluştu.");
    }
  }

  @override
  Future<List<File>> pickMultiImage() async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        imageQuality: 70,
        maxWidth: 1024,
      );

      if (pickedFiles.isEmpty) return [];
      return pickedFiles.map((e) => File(e.path)).toList();
    } catch (e) {
      throw ServerException(message: "Resimler seçilirken bir hata oluştu.");
    }
  }
}