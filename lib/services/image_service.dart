import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/failures.dart';

/// Picks a photo from the gallery and returns it as base64 for Firestore.
///
/// The image is resized and re-compressed on the way in, and anything still over
/// the limit is refused with a readable message, because a Firestore document may
/// not exceed 1 MB and a silent failure at write time would be worse.
class ImageService {
  ImageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  static const int _maxBase64Length = 700000;
  static const int _maxDimension = 480;

  final ImagePicker _picker;

  /// Null means the person closed the gallery without choosing anything.
  Future<String?> pickPhotoAsBase64() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: _maxDimension.toDouble(),
        maxHeight: _maxDimension.toDouble(),
        imageQuality: 70,
      );
      if (file == null) {
        return null;
      }
      final List<int> bytes = await file.readAsBytes();
      final String encoded = base64Encode(bytes);
      if (encoded.length > _maxBase64Length) {
        throw const AppException(
          DeviceFailure('That photo is too large. Pick a smaller one.'),
        );
      }
      return encoded;
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException(DeviceFailure('The photo could not be read: $error'));
    }
  }
}
