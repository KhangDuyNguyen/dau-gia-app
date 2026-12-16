import 'firestore_converters.dart';

/// Hồ sơ người dùng, lưu ở `users/{uid}`.
class UserModel {
  const UserModel({
    required this.uid,
    required this.displayName,
    this.email,
    this.phoneNumber,
    this.avatarUrl,
    this.avatarBase64,
    this.address,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String? email;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? avatarBase64;
  final String? address;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      displayName: map['displayName'] as String? ?? '',
      email: map['email'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      avatarUrl: map['avatarUrl'] as String?,
      avatarBase64: map['avatarBase64'] as String?,
      address: map['address'] as String?,
      createdAt: toDateTime(map['createdAt']),
      updatedAt: toDateTime(map['updatedAt']),
    );
  }

  /// Không gồm `uid` vì uid chính là id của document.
  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'phoneNumber': phoneNumber,
      'avatarUrl': avatarUrl,
      'avatarBase64': avatarBase64,
      'address': address,
      'createdAt': toTimestamp(createdAt),
      'updatedAt': toTimestamp(updatedAt),
    };
  }

  UserModel copyWith({
    String? displayName,
    String? email,
    String? phoneNumber,
    String? avatarUrl,
    String? avatarBase64,
    String? address,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarBase64: avatarBase64 ?? this.avatarBase64,
      address: address ?? this.address,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
