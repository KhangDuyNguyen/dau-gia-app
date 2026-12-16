import 'package:flutter/foundation.dart';

import '../services/bid_service.dart';

/// Trạng thái đặt giá (đang gửi, lỗi) cho màn hình chi tiết. Phụ trách: Dương.
class BidProvider extends ChangeNotifier {
  BidProvider(this._bidService);

  // ignore: unused_field
  final BidService _bidService;

  // ignore: prefer_final_fields
  bool _isPlacing = false; // sẽ được gán khi làm placeBid
  String? _errorMessage;

  bool get isPlacing => _isPlacing;
  String? get errorMessage => _errorMessage;

  // TODO(duong): placeBid(...) gọi _bidService.placeBid, bắt BidException
  // -> _errorMessage, cập nhật _isPlacing và notifyListeners().
}
