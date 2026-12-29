import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../firebase/firebase_config.dart';

/// Exception thrown when image upload, validation, or retrieval fails.
class StorageException implements Exception {
  const StorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Manages Firebase Storage uploads, retrieval, and validation for dog images
/// and user profile photos.
class StorageService {
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  /// Validates file extension and byte size before uploading to Storage.
  static void validateImage({
    required String fileName,
    required Uint8List bytes,
  }) {
    if (bytes.isEmpty) {
      throw const StorageException('Selected image file is empty.');
    }
    if (bytes.lengthInBytes > maxFileSizeBytes) {
      throw const StorageException('Image must be smaller than 5 MB.');
    }
    final ext = _extractExtension(fileName);
    if (!allowedExtensions.contains(ext)) {
      throw const StorageException(
        'Unsupported image format. Use JPG, PNG, or WebP.',
      );
    }
  }

  Future<String> uploadDogImage({
    required XFile file,
    String? dogId,
  }) async {
    final bytes = await file.readAsBytes();
    final name = file.name.isNotEmpty ? file.name : file.path;
    validateImage(fileName: name, bytes: bytes);
    final ext = _extractExtension(name);
    final id = (dogId != null && dogId.isNotEmpty)
        ? dogId
        : FirebaseConfig.generateDocumentId('dog');
    final path = 'dog_images/$id-${DateTime.now().millisecondsSinceEpoch}.$ext';
    return _uploadBytes(path: path, bytes: bytes, ext: ext);
  }

  Future<String> uploadUserProfilePhoto({
    required XFile file,
    required String userId,
  }) async {
    if (userId.trim().isEmpty) {
      throw const StorageException('Sign in before uploading a profile photo.');
    }
    final bytes = await file.readAsBytes();
    final name = file.name.isNotEmpty ? file.name : file.path;
    validateImage(fileName: name, bytes: bytes);
    final ext = _extractExtension(name);
    final path =
        'user_photos/$userId/profile-${DateTime.now().millisecondsSinceEpoch}.$ext';
    return _uploadBytes(path: path, bytes: bytes, ext: ext);
  }

  Future<String> getImageUrl(String storagePath) async {
    if (!FirebaseConfig.isInitialized) {
      throw const StorageException('Firebase Storage is not configured.');
    }
    try {
      return await FirebaseStorage.instance.ref(storagePath).getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException(
        e.message ?? 'Unable to retrieve image from storage.',
      );
    }
  }

  Future<String> _uploadBytes({
    required String path,
    required Uint8List bytes,
    required String ext,
  }) async {
    if (!FirebaseConfig.isInitialized) {
      throw const StorageException(
        'Firebase Storage is unavailable. Enter an image URL instead.',
      );
    }
    try {
      final ref = FirebaseStorage.instance.ref().child(path);
      await ref.putData(
        bytes,
        SettableMetadata(contentType: _mimeTypeFor(ext)),
      );
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageException(e.message ?? 'Unable to upload image.');
    }
  }

  static String _extractExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot == -1 || dot == fileName.length - 1) return '';
    return fileName.substring(dot + 1).toLowerCase();
  }

  static String _mimeTypeFor(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
