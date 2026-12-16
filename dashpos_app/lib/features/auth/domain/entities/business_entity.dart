import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_strings.dart';

enum CashierHistoryPeriod {
  day(AppStrings.periodDay),
  week(AppStrings.periodWeek),
  month(AppStrings.periodMonth);

  const CashierHistoryPeriod(this.value);
  final String value;

  static CashierHistoryPeriod fromValue(String? raw) {
    return CashierHistoryPeriod.values.firstWhere(
      (e) => e.value == raw?.toUpperCase(),
      orElse: () => CashierHistoryPeriod.day,
    );
  }
}

/// Entidad raíz multi-tenant Business (Capa 0 - DATA_MINDMAP.md).
class BusinessEntity extends Equatable {
  const BusinessEntity({
    required this.businessId,
    required this.name,
    this.logoUrl,
    this.primaryColor,
    this.secondaryColor,
    this.currency = AppStrings.defaultCurrency,
    this.nit,
    required this.adminUserId,
    this.cashierHistoryPeriod = CashierHistoryPeriod.day,
    required this.createdAt,
  });

  final String businessId;
  final String name;
  final String? logoUrl;
  final String? primaryColor;
  final String? secondaryColor;
  final String currency;
  final String? nit;
  final String adminUserId;
  final CashierHistoryPeriod cashierHistoryPeriod;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        businessId,
        name,
        logoUrl,
        primaryColor,
        secondaryColor,
        currency,
        nit,
        adminUserId,
        cashierHistoryPeriod,
        createdAt,
      ];
}
