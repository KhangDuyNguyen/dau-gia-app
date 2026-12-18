import '../models/auction_model.dart';

/// Hợp đồng cho phiên đấu giá. Phụ trách: Đạt (feature/dat-auction).
abstract class AuctionService {
  /// Danh sách phiên realtime (dùng `snapshots()`), lọc theo [filter].
  Stream<List<AuctionModel>> watchAuctions({AuctionFilter filter});

  /// Một phiên realtime (null nếu không tồn tại).
  Stream<AuctionModel?> watchAuction(String auctionId);

  /// Các phiên do [sellerId] tạo (màn hình "Đấu giá của tôi"), mới nhất trước.
  Stream<List<AuctionModel>> watchAuctionsBySeller(String sellerId);

  /// Tạo phiên mới, trả về id. `currentPrice` = `startingPrice`, `bidCount` = 0.
  Future<String> createAuction(AuctionModel auction);

  /// Chủ phiên sửa thông tin (chỉ khi chưa có lượt đặt giá).
  /// Trường được sửa: title, description, category, imageUrl, imageBase64,
  /// startingPrice (kèm currentPrice bằng đúng giá đó), bidIncrement, endTime.
  Future<void> updateAuction(String auctionId, Map<String, dynamic> fields);

  /// Chủ phiên hủy phiên (status -> cancelled), chỉ khi chưa có lượt đặt giá.
  Future<void> cancelAuction(String auctionId);

  /// Chủ phiên xóa hẳn phiên (chỉ khi chưa có lượt đặt giá).
  Future<void> deleteAuction(String auctionId);
}

/// Lỗi nghiệp vụ của module auction, message tiếng Việt để hiển thị.
class AuctionException implements Exception {
  const AuctionException(this.message);
  final String message;

  @override
  String toString() => message;
}

enum AuctionSort {
  endingSoon('Sắp kết thúc'),
  newest('Mới nhất'),
  priceLowToHigh('Giá tăng dần'),
  priceHighToLow('Giá giảm dần');

  const AuctionSort(this.label);
  final String label;
}

/// Điều kiện tìm kiếm/lọc danh sách đấu giá.
///
/// Firestore chỉ lọc theo `status` (không cần composite index); tìm theo tên,
/// danh mục, khoảng giá và sắp xếp làm phía client bằng [apply].
class AuctionFilter {
  const AuctionFilter({
    this.keyword = '',
    this.category,
    this.status,
    this.minPrice,
    this.maxPrice,
    this.sort = AuctionSort.endingSoon,
  });

  final String keyword;

  /// null = mọi danh mục.
  final String? category;

  /// `AuctionStatus.active`, `ended`, `cancelled` hoặc null = tất cả.
  /// So sánh với [AuctionModel.effectiveStatusAt] (phiên quá giờ = ended).
  final String? status;
  final int? minPrice;
  final int? maxPrice;
  final AuctionSort sort;

  /// Các bool `clearXxx` dùng để đặt lại giá trị về null (tất cả).
  AuctionFilter copyWith({
    String? keyword,
    String? category,
    String? status,
    int? minPrice,
    int? maxPrice,
    AuctionSort? sort,
    bool clearCategory = false,
    bool clearStatus = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
  }) {
    return AuctionFilter(
      keyword: keyword ?? this.keyword,
      category: clearCategory ? null : (category ?? this.category),
      status: clearStatus ? null : (status ?? this.status),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sort: sort ?? this.sort,
    );
  }

  /// Lọc + sắp xếp danh sách (thuần Dart, dễ viết test).
  List<AuctionModel> apply(List<AuctionModel> source, DateTime now) {
    final kw = normalizeSearchText(keyword);
    final result = source.where((a) {
      if (status != null && a.effectiveStatusAt(now) != status) return false;
      if (category != null && a.category != category) return false;
      if (minPrice != null && a.currentPrice < minPrice!) return false;
      if (maxPrice != null && a.currentPrice > maxPrice!) return false;
      if (kw.isNotEmpty && !normalizeSearchText(a.title).contains(kw)) {
        return false;
      }
      return true;
    }).toList();

    int byEnd(AuctionModel a, AuctionModel b) => a.endTime.compareTo(b.endTime);
    DateTime created(AuctionModel a) => a.createdAt ?? a.startTime;

    switch (sort) {
      case AuctionSort.endingSoon:
        result.sort(byEnd);
      case AuctionSort.newest:
        result.sort((a, b) => created(b).compareTo(created(a)));
      case AuctionSort.priceLowToHigh:
        result.sort((a, b) {
          final c = a.currentPrice.compareTo(b.currentPrice);
          return c != 0 ? c : byEnd(a, b);
        });
      case AuctionSort.priceHighToLow:
        result.sort((a, b) {
          final c = b.currentPrice.compareTo(a.currentPrice);
          return c != 0 ? c : byEnd(a, b);
        });
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      other is AuctionFilter &&
      other.keyword == keyword &&
      other.category == category &&
      other.status == status &&
      other.minPrice == minPrice &&
      other.maxPrice == maxPrice &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(keyword, category, status, minPrice, maxPrice, sort);
}

const _diacriticGroups = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

final Map<String, String> _diacriticMap = {
  for (final e in _diacriticGroups.entries)
    for (final ch in e.value.split('')) ch: e.key,
};

/// Chữ thường, bỏ dấu tiếng Việt, gộp khoảng trắng: "Đồng  Hồ" -> "dong ho".
/// Nhờ vậy gõ "dong ho" vẫn tìm thấy "Đồng hồ cổ".
String normalizeSearchText(String input) {
  final lower = input.toLowerCase().trim();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    buf.write(_diacriticMap[ch] ?? ch);
  }
  return buf.toString().replaceAll(RegExp(r'\s+'), ' ');
}
