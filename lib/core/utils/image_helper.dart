import 'dart:typed_data';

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
  /// TODO(dat): cài đặt bằng ImagePicker + FlutterImageCompress.compressWithFile,
  /// giảm dần quality cho đến khi kích thước < [AppConstants.maxImageBytes].
  static Future<String?> pickAndCompressToBase64({bool fromCamera = false}) {
    throw UnimplementedError('TODO(dat): ImageHelper.pickAndCompressToBase64');
  }

  static bool isWithinLimit(Uint8List bytes) =>
      bytes.lengthInBytes <= AppConstants.maxImageBytes;
}
