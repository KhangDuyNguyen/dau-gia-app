import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/auction_model.dart';
import '../services/auction_service.dart';

/// Trạng thái module auction cho UI. Phụ trách: Đạt.
///
/// - Trang chủ: phiên đang diễn ra, lọc nhanh theo danh mục ([homeFilter]).
/// - Màn hình Tìm kiếm: bộ lọc đầy đủ ([filter]).
/// - Tạo/sửa/hủy/xóa phiên: [isSaving], [errorMessage].
/// Lưu ý: các getter stream trả về stream MỚI mỗi lần gọi. Màn hình nên giữ
/// stream trong State (initState / khi bộ lọc đổi) để StreamBuilder không
/// đăng ký lại listener Firestore mỗi lần build.
class AuctionProvider extends ChangeNotifier {
  AuctionProvider(this._auctionService);

  final AuctionService _auctionService;

  // ---------- Tìm kiếm / lọc ----------
  AuctionFilter _filter = const AuctionFilter();
  AuctionFilter get filter => _filter;

  /// Danh sách realtime theo [filter] (đã lọc + sắp xếp sẵn).
  Stream<List<AuctionModel>> get auctions =>
      _auctionService.watchAuctions(filter: _filter);

  /// Chỉ lọc theo trạng thái ở Firestore; phần còn lại của [filter] áp dụng ở
  /// client bằng `filter.apply(list, now)`, nên gõ từ khóa không phải mở lại
  /// listener. Màn hình Tìm kiếm dùng hàm này.
  Stream<List<AuctionModel>> watchByStatus(String? status) =>
      _auctionService.watchAuctions(filter: AuctionFilter(status: status));

  void updateFilter(AuctionFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    notifyListeners();
  }

  void resetFilter() => updateFilter(const AuctionFilter());

  // ---------- Trang chủ ----------
  AuctionFilter _homeFilter = const AuctionFilter(status: AuctionStatus.active);
  AuctionFilter get homeFilter => _homeFilter;

  /// Phiên đang diễn ra, realtime. Danh mục/sắp xếp của [homeFilter] áp dụng
  /// ở client nên đổi chip không cần mở lại listener Firestore.
  Stream<List<AuctionModel>> get activeAuctions => _auctionService
      .watchAuctions(filter: const AuctionFilter(status: AuctionStatus.active));

  void setHomeCategory(String? category) {
    _homeFilter = category == null
        ? _homeFilter.copyWith(clearCategory: true)
        : _homeFilter.copyWith(category: category);
    notifyListeners();
  }

  void setHomeSort(AuctionSort sort) {
    _homeFilter = _homeFilter.copyWith(sort: sort);
    notifyListeners();
  }

  // ---------- Tạo / sửa / hủy / xóa ----------
  bool _isSaving = false;
  bool get isSaving => _isSaving;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<T?> _run<T>(Future<T> Function() action) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await action();
    } on AuctionException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Có lỗi không xác định. Vui lòng thử lại.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Trả về id phiên mới, hoặc null nếu lỗi (xem [errorMessage]).
  Future<String?> createAuction(AuctionModel auction) =>
      _run(() => _auctionService.createAuction(auction));

  /// Lưu các trường đã sửa. Trả về true nếu thành công.
  Future<bool> updateAuction(String id, Map<String, dynamic> fields) async =>
      await _run(() async {
        await _auctionService.updateAuction(id, fields);
        return true;
      }) ??
      false;

  Future<bool> cancelAuction(String id) async =>
      await _run(() async {
        await _auctionService.cancelAuction(id);
        return true;
      }) ??
      false;

  Future<bool> deleteAuction(String id) async =>
      await _run(() async {
        await _auctionService.deleteAuction(id);
        return true;
      }) ??
      false;

  Stream<AuctionModel?> watchAuction(String id) =>
      _auctionService.watchAuction(id);
}
