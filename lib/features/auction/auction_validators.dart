import '../../core/constants/app_constants.dart';

/// Kiểm tra dữ liệu form Đăng/Sửa phiên đấu giá. Mỗi hàm trả về `null` nếu
/// hợp lệ, hoặc câu báo lỗi tiếng Việt (đúng kiểu `validator` của
/// TextFormField). Phụ trách: Đạt.
class AuctionValidators {
  AuctionValidators._();

  static const int titleMin = 3;
  static const int titleMax = 100;
  static const int descriptionMin = 10;
  static const int descriptionMax = 2000;
  static const int minPrice = 1000;
  static const int maxPrice = 10000000000; // 10 tỷ
  static const Duration minDuration = Duration(minutes: 5);
  static const Duration maxDuration = Duration(days: 30);

  /// "1.500.000", "1,500,000", "1500000 đ" -> 1500000. null nếu không có số.
  static int? parseMoney(String? input) {
    final digits = (input ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty || digits.length > 13) return null;
    return int.tryParse(digits);
  }

  static String? title(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Vui lòng nhập tên sản phẩm';
    if (v.length < titleMin) return 'Tên sản phẩm tối thiểu $titleMin ký tự';
    if (v.length > titleMax) return 'Tên sản phẩm tối đa $titleMax ký tự';
    return null;
  }

  static String? description(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Vui lòng nhập mô tả';
    if (v.length < descriptionMin) {
      return 'Mô tả tối thiểu $descriptionMin ký tự';
    }
    if (v.length > descriptionMax) {
      return 'Mô tả tối đa $descriptionMax ký tự';
    }
    return null;
  }

  static String? category(String? value) {
    if (value == null || value.isEmpty) return 'Vui lòng chọn danh mục';
    if (!AppConstants.categories.contains(value)) {
      return 'Danh mục không hợp lệ';
    }
    return null;
  }

  static String? startPrice(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Vui lòng nhập giá khởi điểm';
    final p = parseMoney(value);
    if (p == null) return 'Giá khởi điểm không hợp lệ';
    if (p < minPrice) return 'Giá khởi điểm tối thiểu 1.000 ₫';
    if (p > maxPrice) return 'Giá khởi điểm tối đa 10 tỷ ₫';
    return null;
  }

  /// Bước giá > 0 và không lớn hơn giá khởi điểm.
  static String? minStep(String? value, String? startPriceText) {
    if ((value ?? '').trim().isEmpty) return 'Vui lòng nhập bước giá';
    final step = parseMoney(value);
    if (step == null) return 'Bước giá không hợp lệ';
    if (step < minPrice) return 'Bước giá tối thiểu 1.000 ₫';
    final start = parseMoney(startPriceText);
    if (start != null && step > start) {
      return 'Bước giá không được lớn hơn giá khởi điểm';
    }
    return null;
  }

  /// Khoảng giá ở màn Tìm kiếm: ô nào cũng bỏ trống được, "từ" không lớn hơn
  /// "đến".
  static String? priceRange(String? from, String? to) {
    bool filled(String? v) => (v ?? '').trim().isNotEmpty;
    final min = parseMoney(from);
    final max = parseMoney(to);
    if ((filled(from) && min == null) || (filled(to) && max == null)) {
      return 'Khoảng giá không hợp lệ';
    }
    if (min != null && max != null && min > max) {
      return 'Giá "từ" không được lớn hơn giá "đến"';
    }
    return null;
  }

  /// Thời gian kết thúc: sau hiện tại ít nhất 5 phút, tối đa 30 ngày.
  static String? endTime(DateTime? value, DateTime now) {
    if (value == null) return 'Vui lòng chọn thời gian kết thúc';
    if (value.isBefore(now.add(minDuration))) {
      return 'Thời gian kết thúc phải sau hiện tại ít nhất 5 phút';
    }
    if (value.isAfter(now.add(maxDuration))) {
      return 'Phiên đấu giá kéo dài tối đa 30 ngày';
    }
    return null;
  }

  /// URL ảnh không bắt buộc; nếu nhập thì phải là http(s).
  static String? imageUrl(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final uri = Uri.tryParse(v);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return 'Đường dẫn ảnh phải bắt đầu bằng http:// hoặc https://';
    }
    return null;
  }
}
