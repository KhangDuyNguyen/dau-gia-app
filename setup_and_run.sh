#!/bin/bash

echo "🚀 Setup và chạy app Đấu Giá"
echo ""

# Step 1: Check Firebase files
echo "=== Bước 1: Kiểm tra Firebase setup ==="
./check_firebase.sh
echo ""

# Step 2: Create firebase_options.dart if not exists
if [ ! -f "lib/firebase_options.dart" ]; then
  echo "⚠️  Tạo firebase_options.dart tạm thời (không kết nối Firebase thật)"
  cp lib/firebase_options.example.dart lib/firebase_options.dart
  echo "✅ Đã tạo lib/firebase_options.dart"
  echo ""
fi

# Step 3: Flutter pub get
echo "=== Bước 2: Cài đặt dependencies ==="
flutter pub get
echo ""

# Step 4: Check Flutter doctor
echo "=== Bước 3: Kiểm tra Flutter setup ==="
flutter doctor
echo ""

# Step 5: List devices
echo "=== Bước 4: Danh sách devices có sẵn ==="
flutter devices
echo ""

# Step 6: Instructions
echo "=== Bước 5: Chạy app ==="
echo ""
echo "📱 iOS Simulator:"
echo "  1. Mở Simulator: open -a Simulator"
echo "  2. Chạy: flutter run"
echo ""
echo "📱 Android Emulator:"
echo "  1. List emulators: flutter emulators"
echo "  2. Start: flutter emulators --launch <tên-emulator>"
echo "  3. Chạy: flutter run"
echo ""
echo "📱 Device thật (iPhone/Android):"
echo "  1. Kết nối qua USB"
echo "  2. Trust device (iOS) hoặc bật USB debugging (Android)"
echo "  3. Chạy: flutter run"
echo ""
echo "⚠️  LƯU Ý:"
echo "  - App sẽ compile nhưng KHÔNG kết nối Firebase thật"
echo "  - Để test đầy đủ, cần 3 files từ Khang:"
echo "    * lib/firebase_options.dart (thật)"
echo "    * android/app/google-services.json"
echo "    * ios/Runner/GoogleService-Info.plist"
echo ""

read -p "Bạn muốn chạy app ngay không? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  echo "Đang chạy app..."
  flutter run
fi
