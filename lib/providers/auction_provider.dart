import 'package:flutter/foundation.dart';

import '../models/auction_model.dart';
import '../services/auction_service.dart';

/// Giữ điều kiện lọc hiện tại và cung cấp stream danh sách. Phụ trách: Đạt.
class AuctionProvider extends ChangeNotifier {
  AuctionProvider(this._auctionService);

  final AuctionService _auctionService;

  AuctionFilter _filter = const AuctionFilter();
  AuctionFilter get filter => _filter;

  /// Danh sách realtime theo filter hiện tại.
  Stream<List<AuctionModel>> get auctions =>
      _auctionService.watchAuctions(filter: _filter);

  void updateFilter(AuctionFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void resetFilter() => updateFilter(const AuctionFilter());

  // TODO(dat): createAuction (validate + gọi service), trạng thái loading/lỗi.
}
