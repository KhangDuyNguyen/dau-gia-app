import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/bid_model.dart';
import '../bid_service.dart';

/// Cài đặt BidService bằng Cloud Firestore. Phụ trách: Dương.
///
/// Gợi ý placeBid:
///   await _db.runTransaction((tx) async {
///     final ref = _db.collection('auctions').doc(auctionId);
///     final snap = await tx.get(ref);
///     ... kiểm tra status, endTime, sellerId, amount >= currentPrice + bidIncrement
///     final bidRef = ref.collection('bids').doc();
///     tx.set(bidRef, {...});
///     tx.update(ref, {'currentPrice': amount, 'highestBidderId': ..., 'bidCount': FieldValue.increment(1), ...});
///   });
class FirestoreBidService implements BidService {
  FirestoreBidService({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  // ignore: unused_field
  final FirebaseFirestore _db;

  @override
  Future<void> placeBid({
    required String auctionId,
    required int amount,
    required String bidderId,
    required String bidderName,
  }) {
    throw UnimplementedError('TODO(duong): placeBid (transaction)');
  }

  @override
  Stream<List<BidModel>> watchBids(String auctionId, {int limit = 50}) {
    throw UnimplementedError('TODO(duong): watchBids');
  }

  @override
  Future<bool> closeAuctionIfExpired(String auctionId) {
    throw UnimplementedError(
      'TODO(duong): closeAuctionIfExpired (transaction)',
    );
  }
}
