import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/auction_model.dart';
import '../../models/bid_model.dart';
import '../bid_service.dart';

/// Cài đặt BidService bằng Cloud Firestore. Phụ trách: Dương.
class FirestoreBidService implements BidService {
  FirestoreBidService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<void> placeBid({
    required String auctionId,
    required int amount,
    required String bidderId,
    required String bidderName,
  }) async {
    try {
      await _db.runTransaction((transaction) async {
        // 1. Đọc auction document trong transaction
        final auctionRef = _db.collection(FirestoreCollections.auctions).doc(auctionId);
        final auctionSnap = await transaction.get(auctionRef);

        if (!auctionSnap.exists) {
          throw const BidException('Phiên đấu giá không tồn tại');
        }

        final auctionData = auctionSnap.data()!;
        final auction = AuctionModel.fromMap(auctionData, auctionId);

        // 2. Validation: Check auction status
        if (auction.status != AuctionStatus.active) {
          throw const BidException('Phiên đấu giá đã kết thúc');
        }

        // 3. Validation: Check auction time
        final now = DateTime.now();
        if (!now.isBefore(auction.endTime)) {
          throw const BidException('Phiên đấu giá đã hết hạn');
        }

        // 4. Validation: Check seller cannot bid on own auction
        if (bidderId == auction.sellerId) {
          throw const BidException('Chủ phiên không thể đặt giá');
        }

        // 5. Validation: Check minimum bid amount
        final minAmount = auction.currentPrice + auction.bidIncrement;
        if (amount < minAmount) {
          throw BidException(
            'Giá đặt phải lớn hơn hoặc bằng ${Formatters.currency(minAmount)}',
          );
        }

        // 6. Create bid document
        final bidRef = auctionRef.collection(FirestoreCollections.bids).doc();
        final bidData = {
          'auctionId': auctionId,
          'bidderId': bidderId,
          'bidderName': bidderName,
          'amount': amount,
          'createdAt': FieldValue.serverTimestamp(),
        };
        transaction.set(bidRef, bidData);

        // 7. Update auction document
        transaction.update(auctionRef, {
          'currentPrice': amount,
          'highestBidderId': bidderId,
          'highestBidderName': bidderName,
          'bidCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on BidException {
      // Rethrow BidException as-is
      rethrow;
    } on FirebaseException catch (e) {
      // Handle transaction conflicts
      if (e.code == 'aborted' || e.code == 'failed-precondition') {
        throw const BidException('Có người vừa đặt giá. Vui lòng thử lại');
      }
      // Rules từ chối: server thấy phiên đã hết giờ (đồng hồ máy chạy chậm)
      // hoặc giá không còn cao hơn giá hiện tại.
      if (e.code == 'permission-denied') {
        throw const BidException(
          'Không đặt được giá: phiên đã kết thúc hoặc giá vừa thay đổi',
        );
      }
      // Network errors
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw const BidException('Không có kết nối mạng. Vui lòng kiểm tra và thử lại');
      }
      rethrow;
    }
  }

  @override
  Stream<List<BidModel>> watchBids(String auctionId, {int limit = 50}) {
    return _db
        .collection(FirestoreCollections.auctions)
        .doc(auctionId)
        .collection(FirestoreCollections.bids)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots(includeMetadataChanges: false)
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return BidModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  @override
  Future<bool> closeAuctionIfExpired(String auctionId) async {
    try {
      bool closed = false;

      await _db.runTransaction((transaction) async {
        // Firestore chạy lại hàm này khi máy khác vừa đóng phiên trước: bỏ kết
        // quả của lượt cũ.
        closed = false;
        final auctionRef = _db.collection(FirestoreCollections.auctions).doc(auctionId);
        final auctionSnap = await transaction.get(auctionRef);

        if (!auctionSnap.exists) {
          return;
        }

        final auctionData = auctionSnap.data()!;
        final auction = AuctionModel.fromMap(auctionData, auctionId);

        // Only close if status is active and time has expired
        final now = DateTime.now();
        if (auction.status == AuctionStatus.active && !now.isBefore(auction.endTime)) {
          transaction.update(auctionRef, {
            'status': AuctionStatus.ended,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          closed = true;
        }
      });

      return closed;
    } catch (e) {
      // Silent failure - auction will be closed by another client
      return false;
    }
  }
}
