import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../user_service.dart';

/// Cài đặt UserService bằng Cloud Firestore. Phụ trách: Hoàng.
class FirestoreUserService implements UserService {
  FirestoreUserService({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(FirestoreCollections.users);

  @override
  Future<UserModel?> getUser(String uid) async {
    final snap = await _users.doc(uid).get();
    final data = snap.data();
    return data == null ? null : UserModel.fromMap(data, snap.id);
  }

  @override
  Stream<UserModel?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : UserModel.fromMap(data, snap.id);
    });
  }

  @override
  Future<void> createOrUpdateUser(UserModel user) {
    final data = user.toMap()
      ..['uid'] = user.uid
      ..['updatedAt'] = FieldValue.serverTimestamp();
    if (user.createdAt == null) data.remove('createdAt');
    return _users.doc(user.uid).set(data, SetOptions(merge: true));
  }

  /// Chỉ ghi các trường được truyền vào, thêm `updatedAt` theo giờ server.
  /// Dùng set(merge) để không lỗi khi document chưa tồn tại (tài khoản cũ).
  @override
  Future<void> updateUser(String uid, Map<String, dynamic> fields) {
    return _users.doc(uid).set({
      ...fields,
      'uid': uid,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
