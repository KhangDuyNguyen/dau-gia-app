import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/bid_model.dart';
import '../models/my_bid_summary.dart';

/// Đọc "Lịch sử đặt giá của tôi". Phụ trách: Hoàng.
///
/// Bid nằm ở `auctions/{id}/bids/{bidId}` nên dùng collection group query
/// trên `bids` lọc theo `bidderId`. Cần:
///  - rule đọc `match /{path=**}/bids/{bidId}` (đã thêm trong firestore.rules);
///  - index collection group cho `bidderId` (firestore.indexes.json).
abstract class MyBidsService {
  Stream<List<MyBidSummary>> watchMyBids(String uid);
}

class FirestoreMyBidsService implements MyBidsService {
  FirestoreMyBidsService({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Stream<List<MyBidSummary>> watchMyBids(String uid) {
    return _db
        .collectionGroup(FirestoreCollections.bids)
        .where('bidderId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
          final bids = snap.docs.map((d) {
            final bid = BidModel.fromMap(d.data(), d.id);
            // Lấy id phiên từ đường dẫn cho chắc (auctions/{id}/bids/{bidId}).
            final auctionId = d.reference.parent.parent?.id ?? bid.auctionId;
            return BidModel(
              id: bid.id,
              auctionId: auctionId,
              bidderId: bid.bidderId,
              bidderName: bid.bidderName,
              amount: bid.amount,
              createdAt: bid.createdAt,
            );
          });
          return MyBidSummary.group(bids);
        });
  }
}
