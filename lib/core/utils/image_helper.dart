import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_constants.dart';

/// Tiện ích ảnh dùng chung (ảnh sản phẩm + ảnh đại diện).
///
/// Không dùng Firebase Storage: ảnh được chọn bằng image_picker, nén bằng
/// flutter_image_compress xuống dưới [AppConstants.maxImageBytes] rồi lưu
/// chuỗi base64 vào Firestore.
class ImageHelper {
  ImageHelper._();

  /// Chọn ảnh từ thư viện/camera, nén và trả về chuỗi base64 (null nếu hủy).
  ///
  /// Giảm dần chất lượng rồi kích thước cho đến khi ảnh < [maxBytes].
  /// Ném [ImageTooLargeException] nếu nén hết mức vẫn quá lớn.
  static Future<String?> pickAndCompressToBase64({
    bool fromCamera = false,
    int maxBytes = AppConstants.maxImageBytes,
  }) async {
    final file = await ImagePicker().pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (file == null) return null;

    const attempts = [
      (1280, 85),
      (1280, 70),
      (1024, 60),
      (800, 50),
      (640, 40),
    ];
    for (final (size, quality) in attempts) {
      final bytes = await FlutterImageCompress.compressWithFile(
        file.path,
        minWidth: size,
        minHeight: size,
        quality: quality,
        format: CompressFormat.jpeg,
      );
      if (bytes != null && bytes.lengthInBytes <= maxBytes) {
        return base64Encode(bytes);
      }
    }
    throw const ImageTooLargeException();
  }

  static bool isWithinLimit(Uint8List bytes) =>
      bytes.lengthInBytes <= AppConstants.maxImageBytes;
}

class ImageTooLargeException implements Exception {
  const ImageTooLargeException();

  @override
  String toString() => 'Ảnh quá lớn, không nén được xuống dưới 300KB.';
}
