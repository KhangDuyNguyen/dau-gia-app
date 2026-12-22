# 📤 Hướng dẫn Push Code lên GitHub

## ⚠️ Yêu cầu trước khi push

**Bạn cần được Khang add vào repo làm collaborator!**

Gửi tin nhắn cho Khang:
```
Khang ơi, em cần anh add em vào collaborators để push code module BIDDING.
GitHub username: txd05
```

---

## ✅ Sau khi được add collaborator:

### Bước 1: Verify bạn đã được add
```bash
# Thử push (sẽ hỏi username/password nếu chưa auth)
git push -u origin feature/bidding-module-duong
```

### Bước 2: Nếu hỏi authentication

**Option A: Dùng GitHub Personal Access Token (khuyến nghị)**

1. Tạo token: https://github.com/settings/tokens
   - Click "Generate new token (classic)"
   - Note: "dau-gia-app push access"
   - Chọn scopes: `repo` (full control)
   - Generate token và copy

2. Push với token:
```bash
git push -u origin feature/bidding-module-duong
# Username: txd05
# Password: <paste token vừa tạo>
```

**Option B: Dùng GitHub CLI (nếu đã login)**
```bash
gh auth login
# Chọn: GitHub.com → HTTPS → Authenticate with web browser
# Sau đó:
git push -u origin feature/bidding-module-duong
```

---

## 📊 Sau khi push thành công:

### Tạo Pull Request:

**Option 1: Dùng web**
1. Vào https://github.com/KhangDuyNguyen/dau-gia-app
2. Sẽ thấy banner "feature/bidding-module-duong had recent pushes"
3. Click "Compare & pull request"
4. Title: "feat: implement bidding module with real-time updates"
5. Description:
```markdown
## Module BIDDING - Implementation Complete

### Implemented Features:
- ✅ FirestoreBidService với transaction-based bidding
- ✅ BidProvider với state management
- ✅ BidPanel (quick bid + manual input)
- ✅ BidHistoryList (real-time updates)
- ✅ CountdownTimer (auto-close)
- ✅ iOS platform support
- ✅ Comprehensive testing guide

### Commits: 10
### Files changed: 100+

### Testing:
Cần 3 files Firebase để test:
- `lib/firebase_options.dart`
- `android/app/google-services.json`  
- `ios/Runner/GoogleService-Info.plist`

Hướng dẫn test: `docs/TESTING_BIDDING.md`

### Documentation:
- `docs/TESTING_BIDDING.md` - Testing guide
- `docs/IOS_ANDROID_SYNC.md` - iOS ↔ Android sync
- `BIDDING_MODULE_SUMMARY.md` - Implementation summary

Ready for review! 🚀
```

**Option 2: Dùng GitHub CLI**
```bash
gh pr create \
  --base main \
  --head feature/bidding-module-duong \
  --title "feat: implement bidding module with real-time updates" \
  --body-file PR_DESCRIPTION.md
```

---

## 🔍 Troubleshooting

### Lỗi: "Permission denied"
→ Chưa được add collaborator, liên hệ Khang

### Lỗi: "Authentication failed"
→ Tạo Personal Access Token và dùng làm password

### Lỗi: "Failed to push some refs"
→ Có thể có conflict với remote, chạy:
```bash
git fetch origin
git rebase origin/main
git push -u origin feature/bidding-module-duong
```

### Lỗi: "Branch develop does not exist"
→ Repo chưa có branch develop, push vào main và tạo PR từ main

---

## ✨ Quick Commands Summary

```bash
# Kiểm tra remote
git remote -v

# Kiểm tra branch hiện tại
git branch

# Xem commits sẵn sàng push
git log --oneline -10

# Push lên remote
git push -u origin feature/bidding-module-duong

# Tạo PR (nếu có gh CLI)
gh pr create --web
```

---

## 📞 Contact

Nếu gặp vấn đề khi push:
1. Check là bạn đã được add collaborator chưa
2. Verify GitHub authentication (gh auth status)
3. Liên hệ Khang nếu vẫn bị permission denied
