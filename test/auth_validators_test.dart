import 'package:dau_gia_app/core/utils/validators.dart';
import 'package:dau_gia_app/services/firebase/auth_error_translator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('chấp nhận email hợp lệ', () {
      expect(Validators.email('khang@gmail.com'), isNull);
      expect(Validators.email(' a.b+c@hutech.edu.vn '), isNull);
    });
    test('từ chối email sai', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('khang'), isNotNull);
      expect(Validators.email('khang@'), isNotNull);
      expect(Validators.email('khang@gmail'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('ít nhất 8 ký tự', () {
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password(''), isNotNull);
    });
    test('nhập lại phải khớp', () {
      expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
      expect(Validators.confirmPassword('abc12346', 'abc12345'), isNotNull);
    });
  });

  group('Validators.normalizePhone', () {
    test('đổi về dạng +84', () {
      expect(Validators.normalizePhone('0912345678'), '+84912345678');
      expect(Validators.normalizePhone('84912345678'), '+84912345678');
      expect(Validators.normalizePhone('+84 912 345 678'), '+84912345678');
      expect(Validators.normalizePhone('091-234-5678'), '+84912345678');
    });
    test('giữ nguyên số quốc tế (số test của Firebase, vd. +1 650...)', () {
      expect(Validators.normalizePhone('+1 650-555-3434'), '+16505553434');
      expect(Validators.normalizePhone('+84 900 000 001'), '+84900000001');
      expect(Validators.normalizePhone('+1 23'), isNull); // quá ngắn
      expect(Validators.normalizePhone('+0123456789'), isNull);
    });
    test('từ chối số sai', () {
      expect(
        Validators.normalizePhone('0123456789'),
        isNull,
      ); // đầu số 1 không hợp lệ
      expect(Validators.normalizePhone('091234567'), isNull); // thiếu số
      expect(Validators.normalizePhone('abc'), isNull);
      expect(Validators.normalizePhone(''), isNull);
    });
  });

  group('Validators.otp', () {
    test('đúng 6 chữ số', () {
      expect(Validators.otp('123456'), isNull);
      expect(Validators.otp('12345'), isNotNull);
      expect(Validators.otp('12345a'), isNotNull);
      expect(Validators.otp(''), isNotNull);
    });
  });

  group('authErrorMessage', () {
    test('mã lỗi phổ biến có tiếng Việt', () {
      expect(authErrorMessage('invalid-credential'), contains('không đúng'));
      expect(
        authErrorMessage('email-already-in-use'),
        contains('đã được đăng ký'),
      );
      expect(authErrorMessage('invalid-verification-code'), contains('OTP'));
    });
    test('ô trống / phiên hết hạn cũng có tiếng Việt', () {
      expect(authErrorMessage('channel-error'), contains('đầy đủ'));
      expect(authErrorMessage('user-token-expired'), contains('đăng nhập lại'));
      expect(authErrorMessage('expired-action-code'), contains('hết hạn'));
    });
    test('mã lạ vẫn có thông báo', () {
      expect(authErrorMessage('abc-xyz'), contains('abc-xyz'));
    });
  });
}
