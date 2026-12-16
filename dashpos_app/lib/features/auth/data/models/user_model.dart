import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.userId,
    required super.businessId,
    required super.email,
    required super.displayName,
    required super.role,
    super.isActive,
    super.invitationCodeId,
    required super.createdAt,
  });

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserModel(
      userId: (data['userId'] as String?) ?? doc.id,
      businessId: (data['businessId'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      displayName: (data['displayName'] as String?) ?? '',
      role: UserRole.fromValue(data['role'] as String?),
      isActive: (data['isActive'] as bool?) ?? true,
      invitationCodeId: data['invitationCodeId'] as String?,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'userId': userId,
      'businessId': businessId,
      'email': email,
      'displayName': displayName,
      'role': role.value,
      'isActive': isActive,
      'invitationCodeId': invitationCodeId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

DateTime _parseDate(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.now();
}
