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

  // TODO: Implement placeBid (Day 3)
  // TODO: Implement getBidHistory (Day 4)
  // TODO: Implement getAuctionBidsStream (Day 4)
}
