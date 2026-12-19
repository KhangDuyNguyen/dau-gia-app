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

# Check google-services.json
if [ -f "android/app/google-services.json" ]; then
  echo "✅ android/app/google-services.json: CÓ"
else
  echo "❌ android/app/google-services.json: CHƯA CÓ"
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

if [ -f "lib/firebase_options.dart" ] && [ -f "android/app/google-services.json" ]; then
  echo "✅ Đã sẵn sàng để test với Firebase thật!"
  echo ""
  echo "Bước tiếp theo:"
  echo "1. flutter pub get"
  echo "2. flutter run"
  echo "3. Làm theo hướng dẫn trong docs/TESTING_BIDDING.md"
else
  echo "⚠️  Chưa sẵn sàng test với Firebase thật"
  echo ""
  echo "Cần làm:"
  if [ ! -f "lib/firebase_options.dart" ]; then
    echo "  - Lấy file firebase_options.dart từ Khang"
  fi
  if [ ! -f "android/app/google-services.json" ]; then
    echo "  - Lấy file google-services.json từ Khang"
  fi
  echo ""
  echo "Để test code compilation (không Firebase):"
  echo "  cp lib/firebase_options.example.dart lib/firebase_options.dart"
  echo "  flutter analyze"
fi
