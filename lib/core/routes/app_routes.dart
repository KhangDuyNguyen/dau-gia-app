/// Tên đường dẫn (path) của mọi màn hình. Dùng: `context.push(AppRoutes.register)`.
class AppRoutes {
  AppRoutes._();

  // auth (Khang)
  /// Màn chờ lúc mở app, trong khi Firebase khôi phục phiên đăng nhập.
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String phoneLogin = '/phone-login';
  static const String otpVerify = '/otp-verify';
  static const String forgotPassword = '/forgot-password';
  static const String verifyEmail = '/verify-email';

  // trang chủ có thanh điều hướng dưới: Đấu giá / Yêu thích / Hồ sơ
  static const String home = '/home';

  // auction (Đạt)
  static const String search = '/search';
  static const String createAuction = '/auction/create';
  static const String auctionDetail = '/auction/:id';
  static String auctionDetailPath(String id) => '/auction/$id';
  static const String editAuction = '/auction/:id/edit';
  static String editAuctionPath(String id) => '/auction/$id/edit';

  // profile (Hoàng)
  static const String editProfile = '/profile/edit';
  static const String myAuctions = '/profile/my-auctions';
  static const String myBids = '/profile/my-bids';
  static const String recentViews = '/profile/recent';
  static const String changePassword = '/profile/change-password';
  static const String settings = '/settings';
}
