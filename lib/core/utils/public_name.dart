import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../services/user_service.dart';

/// Tên mặc định của tài khoản đăng nhập bằng SĐT, vd. "Người dùng 001".
/// Chỉ dùng 3 số cuối vì mọi người đều thấy tên này.
String phoneAccountName(String? phone) {
  final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  return digits.length < 3
      ? 'Người dùng mới'
      : 'Người dùng ${digits.substring(digits.length - 3)}';
}

/// Tên hiện cho người khác thấy (người bán, người đặt giá).
///
/// Ưu tiên hồ sơ `users/{uid}` vì màn Sửa hồ sơ chỉ ghi vào đó, sau đó tới tên
/// của tài khoản Firebase. Không có tên thì dùng phần trước @ của email hoặc
/// [phoneAccountName], không để lộ nguyên email hay SĐT.
Future<String> publicNameOf(User user, UserService users) async {
  String? profileName;
  try {
    profileName = (await users.getUser(user.uid))?.displayName;
  } catch (_) {
    // Không đọc được hồ sơ (mất mạng...): dùng thông tin tài khoản bên dưới.
  }
  final names = [profileName, user.displayName, user.email?.split('@').first];
  for (final name in names) {
    if (name != null && name.trim().isNotEmpty) return name.trim();
  }
  return phoneAccountName(user.phoneNumber);
}
