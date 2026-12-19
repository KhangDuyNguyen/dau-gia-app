import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/auction_model.dart';
import '../models/bid_model.dart';
import '../services/bid_service.dart';

/// Trạng thái đặt giá (đang gửi, lỗi) cho màn hình chi tiết. Phụ trách: Dương.
class BidProvider extends ChangeNotifier {
  BidProvider(this._bidService);

  final BidService _bidService;

  bool _isPlacing = false;
  String? _errorMessage;

  bool get isPlacing => _isPlacing;
  String? get errorMessage => _errorMessage;

  /// Đặt giá với state management
  Future<void> placeBid({
    required String auctionId,
    required int amount,
    required String bidderId,
    required String bidderName,
  }) async {
    _isPlacing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _bidService.placeBid(
        auctionId: auctionId,
        amount: amount,
        bidderId: bidderId,
        bidderName: bidderName,
      );
    } on BidException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      // Handle network errors
      if (e.toString().contains('network') ||
          e.toString().contains('connection') ||
          e.toString().contains('unavailable')) {
        _errorMessage = 'Không có kết nối mạng. Vui lòng kiểm tra và thử lại';
      } else {
        _errorMessage = 'Có lỗi xảy ra. Vui lòng thử lại';
      }
    } finally {
      _isPlacing = false;
      notifyListeners();
    }
  }

  /// Watch bids stream (passthrough)
  Stream<List<BidModel>> watchBids(String auctionId) {
    return _bidService.watchBids(auctionId);
  }

  /// Close auction when expired
  Future<void> closeAuctionIfExpired(String auctionId) async {
    try {
      await _bidService.closeAuctionIfExpired(auctionId);
    } catch (e) {
      // Silent failure - auction will be closed by another client
    }
  }

  /// Clear error message
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    // Cancel any active operations if needed
    super.dispose();
  }
}
