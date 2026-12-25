import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../models/auction_model.dart';
import '../auction_service.dart';

/// Cài đặt AuctionService bằng Cloud Firestore. Phụ trách: Đạt.
///
/// Truy vấn chỉ dùng điều kiện trên MỘT trường (`status` hoặc `sellerId`) nên
/// không cần tạo composite index; phần tìm kiếm/sắp xếp làm ở client
/// ([AuctionFilter.apply]) — đủ nhanh với quy mô đồ án.
class FirestoreAuctionService implements AuctionService {
  FirestoreAuctionService({FirebaseFirestore? db, DateTime Function()? clock})
    : _db = db ?? FirebaseFirestore.instance,
      _now = clock ?? DateTime.now;

  final FirebaseFirestore _db;
  final DateTime Function() _now;

  CollectionReference<Map<String, dynamic>> get _auctions =>
      _db.collection(FirestoreCollections.auctions);

  List<AuctionModel> _toModels(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => AuctionModel.fromMap(d.data(), d.id)).toList();

  @override
  Stream<List<AuctionModel>> watchAuctions({
    AuctionFilter filter = const AuctionFilter(),
  }) {
    Query<Map<String, dynamic>> query = _auctions;
    switch (filter.status) {
      case AuctionStatus.active:
        query = query.where('status', isEqualTo: AuctionStatus.active);
      case AuctionStatus.ended:
        // "Đã kết thúc" gồm cả phiên active đã quá giờ mà chưa ai đóng.
        query = query.where(
          'status',
          whereIn: [AuctionStatus.active, AuctionStatus.ended],
        );
      case AuctionStatus.cancelled:
        query = query.where('status', isEqualTo: AuctionStatus.cancelled);
    }
    return query.snapshots().map((s) => filter.apply(_toModels(s), _now()));
  }

  @override
  Stream<AuctionModel?> watchAuction(String auctionId) {
    return _auctions.doc(auctionId).snapshots().map((d) {
      final data = d.data();
      return data == null ? null : AuctionModel.fromMap(data, d.id);
    });
  }

  @override
  Stream<List<AuctionModel>> watchAuctionsBySeller(String sellerId) {
    return _auctions
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map(
          (s) => const AuctionFilter(sort: AuctionSort.newest).apply(
            _toModels(s),
            _now(),
          ),
        );
  }

  @override
  Future<String> createAuction(AuctionModel auction) async {
    final doc = _auctions.doc();
    final data = auction.toMap()
      ..['currentPrice'] = auction.startingPrice
      ..['bidCount'] = 0
      ..['highestBidderId'] = null
      ..['highestBidderName'] = null
      ..['status'] = AuctionStatus.active
      ..['createdAt'] = FieldValue.serverTimestamp()
      ..['updatedAt'] = FieldValue.serverTimestamp();
    try {
      await doc.set(data);
    } on FirebaseException catch (e) {
      // Form đã kiểm tra dữ liệu nên rules từ chối thường là do đồng hồ máy chạy
      // chậm: giờ kết thúc vừa chọn đã qua so với giờ server.
      if (e.code == 'permission-denied') {
        throw const AuctionException(
          'Máy chủ không nhận phiên này. Hãy kiểm tra ngày giờ trên máy '
          'rồi chọn lại thời gian kết thúc.',
        );
      }
      throw AuctionException(_message(e, 'Không tạo được phiên đấu giá.'));
    }
    return doc.id;
  }

  /// Kiểm tra trong transaction để báo lỗi tiếng Việt rõ ràng; rules vẫn là
  /// lớp chặn cuối cùng nếu có người đặt giá đúng lúc đang sửa.
  Future<void> _ownerUpdate(
    String auctionId,
    Map<String, dynamic> fields,
    String failMessage,
  ) async {
    final ref = _auctions.doc(auctionId);
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final data = snap.data();
        if (data == null) {
          throw const AuctionException('Phiên đấu giá không còn tồn tại.');
        }
        final current = AuctionModel.fromMap(data, snap.id);
        if (current.hasBids) {
          throw const AuctionException(
            'Phiên đã có người đặt giá, không thể sửa hoặc hủy.',
          );
        }
        if (current.isEndedAt(_now())) {
          throw const AuctionException('Phiên đã kết thúc hoặc đã bị hủy.');
        }
        tx.update(ref, {...fields, 'updatedAt': FieldValue.serverTimestamp()});
      });
    } on FirebaseException catch (e) {
      throw AuctionException(_message(e, failMessage));
    }
  }

  @override
  Future<void> updateAuction(String auctionId, Map<String, dynamic> fields) {
    final data = Map<String, dynamic>.from(fields);
    if (data['title'] is String) {
      data['titleLower'] = (data['title'] as String).toLowerCase();
    }
    if (data['endTime'] is DateTime) {
      data['endTime'] = Timestamp.fromDate(data['endTime'] as DateTime);
    }
    // Chưa ai đặt giá nên giá hiện tại luôn bằng giá khởi điểm.
    if (data['startingPrice'] is int) {
      data['currentPrice'] = data['startingPrice'];
    }
    return _ownerUpdate(auctionId, data, 'Không lưu được thay đổi.');
  }

  @override
  Future<void> cancelAuction(String auctionId) => _ownerUpdate(auctionId, {
    'status': AuctionStatus.cancelled,
  }, 'Không hủy được phiên.');

  @override
  Future<void> deleteAuction(String auctionId) async {
    final ref = _auctions.doc(auctionId);
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final data = snap.data();
        if (data == null) {
          throw const AuctionException('Phiên đấu giá không còn tồn tại.');
        }
        if (AuctionModel.fromMap(data, snap.id).hasBids) {
          throw const AuctionException(
            'Phiên đã có người đặt giá, không thể xóa.',
          );
        }
        tx.delete(ref);
      });
    } on FirebaseException catch (e) {
      throw AuctionException(_message(e, 'Không xóa được phiên.'));
    }
  }

  String _message(FirebaseException e, String fallback) {
    switch (e.code) {
      case 'permission-denied':
        return 'Bạn không có quyền thực hiện thao tác này '
            '(phiên đã có người đặt giá hoặc không phải phiên của bạn).';
      case 'unavailable':
        return 'Mất kết nối mạng. Vui lòng thử lại.';
      case 'not-found':
        return 'Phiên đấu giá không còn tồn tại.';
      default:
        return fallback;
    }
  }
}
