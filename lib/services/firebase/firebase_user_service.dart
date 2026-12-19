import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../user_service.dart';

/// Cài đặt UserService bằng Cloud Firestore. Phụ trách: Hoàng.
class FirestoreUserService implements UserService {
  FirestoreUserService({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // ignore: unused_element
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(FirestoreCollections.users);

  @override
  Future<UserModel?> getUser(String uid) {
    throw UnimplementedError('TODO(hoang): getUser');
  }

  @override
  Stream<UserModel?> watchUser(String uid) {
    throw UnimplementedError('TODO(hoang): watchUser');
  }

  @override
  Future<void> createOrUpdateUser(UserModel user) {
    throw UnimplementedError('TODO(hoang): createOrUpdateUser');
  }

  @override
  Future<void> updateUser(String uid, Map<String, dynamic> fields) {
    throw UnimplementedError('TODO(hoang): updateUser');
  }
}
