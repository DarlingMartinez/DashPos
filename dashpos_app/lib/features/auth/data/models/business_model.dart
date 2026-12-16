import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/business_entity.dart';

class BusinessModel extends BusinessEntity {
  const BusinessModel({
    required super.businessId,
    required super.name,
    super.logoUrl,
    super.primaryColor,
    super.secondaryColor,
    super.currency,
    super.nit,
    required super.adminUserId,
    super.cashierHistoryPeriod,
    required super.createdAt,
  });

  factory BusinessModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return BusinessModel(
      businessId: (data['businessId'] as String?) ?? doc.id,
      name: (data['name'] as String?) ?? '',
      logoUrl: data['logoUrl'] as String?,
      primaryColor: data['primaryColor'] as String?,
      secondaryColor: data['secondaryColor'] as String?,
      currency: (data['currency'] as String?) ?? 'COP',
      nit: data['nit'] as String?,
      adminUserId: (data['adminUserId'] as String?) ?? '',
      cashierHistoryPeriod: CashierHistoryPeriod.fromValue(
        data['cashierHistoryPeriod'] as String?,
      ),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'businessId': businessId,
      'name': name,
      'logoUrl': logoUrl,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'currency': currency,
      'nit': nit,
      'adminUserId': adminUserId,
      'cashierHistoryPeriod': cashierHistoryPeriod.value,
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
