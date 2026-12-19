import 'package:dau_gia_app/features/profile/profile_validators.dart';
import 'package:dau_gia_app/features/profile/services/account_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProfileValidators', () {
    test('SĐT không bắt buộc nhưng phải hợp lệ nếu nhập', () {
      expect(ProfileValidators.optionalPhone(''), isNull);
      expect(ProfileValidators.optionalPhone('0912345678'), isNull);
      expect(ProfileValidators.optionalPhone('12345'), isNotNull);
    });

    test('URL ảnh phải là http/https', () {
      expect(ProfileValidators.avatarUrl('https://a.com/x.jpg'), isNull);
      expect(ProfileValidators.avatarUrl('ftp://a.com/x.jpg'), isNotNull);
      expect(ProfileValidators.avatarUrl('abc'), isNotNull);
      expect(ProfileValidators.avatarUrl(''), isNotNull);
    });

    test('mật khẩu mới >= 8 ký tự và khác mật khẩu cũ', () {
      expect(ProfileValidators.newPassword('12345678', 'old12345'), isNull);
      expect(ProfileValidators.newPassword('123', 'old12345'), isNotNull);
      expect(ProfileValidators.newPassword('old12345', 'old12345'), isNotNull);
    });

    test('địa chỉ tối đa 200 ký tự', () {
      expect(ProfileValidators.address('a' * 200), isNull);
      expect(ProfileValidators.address('a' * 201), isNotNull);
    });
  });

  test('dịch lỗi đổi mật khẩu sang tiếng Việt', () {
    expect(translateAccountError('invalid-credential'), contains('không đúng'));
    expect(translateAccountError('weak-password'), contains('yếu'));
    expect(translateAccountError('abc'), contains('abc'));
  });
}
