import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/services/storage_service.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  test('StorageService.validateImage rejects empty, oversized, and invalid formats',
      () {
    expect(
      () => StorageService.validateImage(
        fileName: 'buddy.jpg',
        bytes: Uint8List(0),
      ),
      throwsA(
        isA<StorageException>().having(
          (e) => e.message,
          'message',
          'Selected image file is empty.',
        ),
      ),
    );

    expect(
      () => StorageService.validateImage(
        fileName: 'buddy.png',
        bytes: Uint8List(StorageService.maxFileSizeBytes + 1),
      ),
      throwsA(
        isA<StorageException>().having(
          (e) => e.message,
          'message',
          'Image must be smaller than 5 MB.',
        ),
      ),
    );

    expect(
      () => StorageService.validateImage(
        fileName: 'buddy.txt',
        bytes: Uint8List.fromList([1, 2, 3]),
      ),
      throwsA(
        isA<StorageException>().having(
          (e) => e.message,
          'message',
          'Unsupported image format. Use JPG, PNG, or WebP.',
        ),
      ),
    );

    expect(
      () => StorageService.validateImage(
        fileName: 'buddy.webp',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
      ),
      returnsNormally,
    );
  });

  test('StorageService handles unconfigured Firebase Storage gracefully',
      () async {
    final storage = StorageService();
    final xfile = XFile.fromData(
      Uint8List.fromList([10, 20, 30]),
      name: 'avatar.jpg',
      path: 'avatar.jpg',
    );

    await expectLater(
      () => storage.uploadDogImage(file: xfile, dogId: 'dog-1'),
      throwsA(
        isA<StorageException>().having(
          (e) => e.message,
          'message',
          contains('Firebase Storage is unavailable'),
        ),
      ),
    );

    await expectLater(
      () => storage.uploadUserProfilePhoto(file: xfile, userId: ''),
      throwsA(
        isA<StorageException>().having(
          (e) => e.message,
          'message',
          'Sign in before uploading a profile photo.',
        ),
      ),
    );

    await expectLater(
      () => storage.getImageUrl('dog_images/dog-1.jpg'),
      throwsA(isA<StorageException>()),
    );
  });
}
