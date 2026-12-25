import 'package:cloud_firestore/cloud_firestore.dart';

class BidException implements Exception {
  final String message;
  final String? code;
  BidException(this.message, {this.code});
  @override
  String toString() => 'BidException: $message${code != null ? " (code: $code)" : ""}';
}

class FirestoreBidService {
  final FirebaseFirestore _firestore;
  FirestoreBidService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> placeBid({
    required String auctionId,
    required String userId,
    required double bidAmount,
  }) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final auctionRef = _firestore.collection('auctions').doc(auctionId);
        final auctionDoc = await transaction.get(auctionRef);
        if (!auctionDoc.exists) {
          throw BidException('Phiên đấu giá không tồn tại', code: 'auction_not_found');
        }
        final auctionData = auctionDoc.data()!;
        final currentPrice = (auctionData['currentPrice'] ?? 0).toDouble();
        final bidIncrement = (auctionData['bidIncrement'] ?? 0).toDouble();
        final status = auctionData['status'] ?? '';
        if (status != 'active') {
          throw BidException('Phiên đấu giá không còn hoạt động', code: 'auction_inactive');
        }
        if (bidAmount <= currentPrice) {
          throw BidException('Giá đặt phải lớn hơn giá hiện tại', code: 'bid_too_low');
        }
        if (bidAmount < currentPrice + bidIncrement) {
          throw BidException('Giá đặt phải lớn hơn hoặc bằng giá hiện tại + bước giá', code: 'bid_increment_invalid');
        }
        final bidRef = _firestore.collection('bids').doc();
        transaction.set(bidRef, {
          'auctionId': auctionId,
          'userId': userId,
          'amount': bidAmount,
          'timestamp': FieldValue.serverTimestamp(),
        });
        transaction.update(auctionRef, {
          'currentPrice': bidAmount,
          'lastBidderId': userId,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on BidException {
      rethrow;
    } on FirebaseException catch (e) {
      throw BidException('Lỗi kết nối Firebase: ${e.message}', code: e.code);
    } catch (e) {
      throw BidException('Lỗi không xác định: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getBidHistory(String auctionId) async {
    try {
      final snapshot = await _firestore
          .collection('bids')
          .where('auctionId', isEqualTo: auctionId)
          .orderBy('timestamp', descending: true)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {'id': doc.id, ...data};
      }).toList();
    } on FirebaseException catch (e) {
      throw BidException('Lỗi lấy lịch sử: ${e.message}', code: e.code);
    }
  }

  Stream<List<Map<String, dynamic>>> getAuctionBidsStream(String auctionId) {
    return _firestore
        .collection('bids')
        .where('auctionId', isEqualTo: auctionId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {'id': doc.id, ...data};
      }).toList();
    });
  }
}
