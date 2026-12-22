#!/bin/bash

echo "=== Kiểm tra Firebase Setup ==="
echo ""

# Check firebase_options.dart
if [ -f "lib/firebase_options.dart" ]; then
  echo "✅ lib/firebase_options.dart: CÓ"
else
  echo "❌ lib/firebase_options.dart: CHƯA CÓ"
  echo "   → Xin file từ Khang hoặc copy từ firebase_options.example.dart"
fi

# Check google-services.json (Android)
if [ -f "android/app/google-services.json" ]; then
  echo "✅ android/app/google-services.json: CÓ (Android)"
else
  echo "❌ android/app/google-services.json: CHƯA CÓ (Android)"
  echo "   → Xin file từ Khang"
fi

# Check GoogleService-Info.plist (iOS)
if [ -f "ios/Runner/GoogleService-Info.plist" ]; then
  echo "✅ ios/Runner/GoogleService-Info.plist: CÓ (iOS)"
else
  echo "❌ ios/Runner/GoogleService-Info.plist: CHƯA CÓ (iOS)"
  echo "   → Xin file từ Khang"
fi

echo ""
echo "=== Kiểm tra Module BIDDING ==="
echo ""

# Check BidService
if [ -f "lib/services/firebase/firebase_bid_service.dart" ]; then
  echo "✅ FirestoreBidService: CÓ"
else
  echo "❌ FirestoreBidService: CHƯA CÓ"
fi

# Check BidProvider
if [ -f "lib/providers/bid_provider.dart" ]; then
  echo "✅ BidProvider: CÓ"
else
  echo "❌ BidProvider: CHƯA CÓ"
fi

# Check UI Widgets
if [ -f "lib/features/bidding/widgets/bid_panel.dart" ]; then
  echo "✅ BidPanel: CÓ"
else
  echo "❌ BidPanel: CHƯA CÓ"
fi

if [ -f "lib/features/bidding/widgets/bid_history_list.dart" ]; then
  echo "✅ BidHistoryList: CÓ"
else
  echo "❌ BidHistoryList: CHƯA CÓ"
fi

if [ -f "lib/features/bidding/widgets/countdown_timer.dart" ]; then
  echo "✅ CountdownTimer: CÓ"
else
  echo "❌ CountdownTimer: CHƯA CÓ"
fi

echo ""
echo "=== Kết luận ==="
echo ""

HAS_DART=false
HAS_ANDROID=false
HAS_IOS=false

if [ -f "lib/firebase_options.dart" ]; then
  HAS_DART=true
fi

if [ -f "android/app/google-services.json" ]; then
  HAS_ANDROID=true
fi

if [ -f "ios/Runner/GoogleService-Info.plist" ]; then
  HAS_IOS=true
fi

if [ "$HAS_DART" = true ]; then
  if [ "$HAS_ANDROID" = true ] && [ "$HAS_IOS" = true ]; then
    echo "✅ Đã sẵn sàng để test trên cả Android và iOS!"
  elif [ "$HAS_ANDROID" = true ]; then
    echo "✅ Đã sẵn sàng để test trên Android!"
    echo "⚠️  iOS: Chưa có GoogleService-Info.plist"
  elif [ "$HAS_IOS" = true ]; then
    echo "✅ Đã sẵn sàng để test trên iOS!"
    echo "⚠️  Android: Chưa có google-services.json"
  else
    echo "⚠️  Có firebase_options.dart nhưng thiếu file platform-specific"
  fi
  
  echo ""
  echo "Bước tiếp theo:"
  echo "1. flutter pub get"
  
  if [ "$HAS_IOS" = true ]; then
    echo "2a. iOS Simulator: open -a Simulator && flutter run"
    echo "2b. iOS Device: flutter run (kết nối iPhone qua USB)"
  fi
  
  if [ "$HAS_ANDROID" = true ]; then
    echo "2c. Android: flutter emulators --launch <tên> && flutter run"
  fi
  
  echo "3. Làm theo hướng dẫn trong docs/TESTING_BIDDING.md"
else
  echo "⚠️  Chưa sẵn sàng test với Firebase thật"
  echo ""
  echo "Cần làm:"
  if [ "$HAS_DART" = false ]; then
    echo "  - Lấy file firebase_options.dart từ Khang"
  fi
  if [ "$HAS_ANDROID" = false ]; then
    echo "  - Lấy file google-services.json từ Khang (cho Android)"
  fi
  if [ "$HAS_IOS" = false ]; then
    echo "  - Lấy file GoogleService-Info.plist từ Khang (cho iOS)"
  fi
  echo ""
  echo "Để test code compilation (không Firebase):"
  echo "  cp lib/firebase_options.example.dart lib/firebase_options.dart"
  echo "  flutter analyze"
fi

echo ""
echo "=== Platform hỗ trợ ==="
if [ -d "android" ]; then
  echo "✅ Android"
fi
if [ -d "ios" ]; then
  echo "✅ iOS"
fi
