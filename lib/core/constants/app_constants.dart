/// Hằng số dùng chung cho toàn app.
library;

class AppConstants {
  AppConstants._();

  static const String appName = 'Đấu Giá Online';

  /// Ảnh lưu base64 trong Firestore phải nhỏ hơn mức này (không dùng Storage).
  static const int maxImageBytes = 300 * 1024;

  /// Bước giá mặc định (VND) khi người bán không nhập.
  static const int defaultBidIncrement = 10000;

  static const List<String> categories = [
    'Điện tử',
    'Thời trang',
    'Đồ gia dụng',
    'Sách',
    'Đồ sưu tầm',
    'Khác',
  ];
}

/// Tên collection Firestore. Cấu trúc:
///   users/{uid}
///   auctions/{auctionId}
///   auctions/{auctionId}/bids/{bidId}
class FirestoreCollections {
  FirestoreCollections._();

  static const String users = 'users';
  static const String auctions = 'auctions';
  static const String bids = 'bids';
}

/// Trạng thái phiên đấu giá (trường `status` của auction).
class AuctionStatus {
  AuctionStatus._();

  static const String active = 'active';
  static const String ended = 'ended';

  /// Chủ phiên hủy khi chưa có lượt đặt giá nào.
  static const String cancelled = 'cancelled';

  static const List<String> values = [active, ended, cancelled];

  /// Nhãn tiếng Việt để hiển thị.
  static String label(String status) {
    switch (status) {
      case active:
        return 'Đang diễn ra';
      case ended:
        return 'Đã kết thúc';
      case cancelled:
        return 'Đã hủy';
      default:
        return status;
    }
  }
}

/// Khóa shared_preferences.
class PrefKeys {
  PrefKeys._();

  static const String themeMode = 'theme_mode';
  static const String lastEmail = 'last_email';

  /// false: lần mở app sau sẽ đăng xuất phiên cũ (ô "Ghi nhớ đăng nhập").
  static const String rememberMe = 'remember_me';
}
