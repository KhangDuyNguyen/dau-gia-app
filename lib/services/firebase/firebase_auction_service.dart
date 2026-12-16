import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../models/auction_model.dart';
import '../auction_service.dart';

/// Cài đặt AuctionService bằng Cloud Firestore. Phụ trách: Đạt.
class FirestoreAuctionService implements AuctionService {
  FirestoreAuctionService({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // ignore: unused_element
  CollectionReference<Map<String, dynamic>> get _auctions =>
      _db.collection(FirestoreCollections.auctions);

  @override
  Stream<List<AuctionModel>> watchAuctions({
    AuctionFilter filter = const AuctionFilter(),
  }) {
    throw UnimplementedError('TODO(dat): watchAuctions');
  }

  @override
  Stream<AuctionModel?> watchAuction(String auctionId) {
    throw UnimplementedError('TODO(dat): watchAuction');
  }

  @override
  Stream<List<AuctionModel>> watchAuctionsBySeller(String sellerId) {
    throw UnimplementedError('TODO(dat): watchAuctionsBySeller');
  }

  @override
  Future<String> createAuction(AuctionModel auction) {
    throw UnimplementedError('TODO(dat): createAuction');
  }

  @override
  Future<void> updateAuction(String auctionId, Map<String, dynamic> fields) {
    throw UnimplementedError('TODO(dat): updateAuction');
  }

  @override
  Future<void> deleteAuction(String auctionId) {
    throw UnimplementedError('TODO(dat): deleteAuction');
  }
}
