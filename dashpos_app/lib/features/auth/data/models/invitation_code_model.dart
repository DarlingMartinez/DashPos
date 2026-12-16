import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/invitation_code_entity.dart';

class InvitationCodeModel extends InvitationCodeEntity {
  const InvitationCodeModel({
    required super.codeId,
    required super.businessId,
    required super.code,
    required super.generatedByAdminId,
    super.usedByUserId,
    required super.status,
    required super.expiresAt,
    required super.createdAt,
  });

  factory InvitationCodeModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return InvitationCodeModel(
      codeId: (data['codeId'] as String?) ?? doc.id,
      businessId: (data['businessId'] as String?) ?? '',
      code: (data['code'] as String?) ?? '',
      generatedByAdminId: (data['generatedByAdminId'] as String?) ?? '',
      usedByUserId: data['usedByUserId'] as String?,
      status: InvitationCodeStatus.fromValue(data['status'] as String?),
      expiresAt: _parseDate(data['expiresAt']),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'codeId': codeId,
      'businessId': businessId,
      'code': code,
      'generatedByAdminId': generatedByAdminId,
      'usedByUserId': usedByUserId,
      'status': status.value,
      'expiresAt': Timestamp.fromDate(expiresAt),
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
