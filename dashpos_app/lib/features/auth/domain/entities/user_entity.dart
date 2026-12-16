import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_strings.dart';

enum UserRole {
  admin(AppStrings.roleAdmin),
  cashier(AppStrings.roleCashier);

  const UserRole(this.value);
  final String value;

  static UserRole fromValue(String? raw) {
    return UserRole.values.firstWhere(
      (e) => e.value == raw?.toUpperCase(),
      orElse: () => UserRole.cashier,
    );
  }
}

/// Entidad de usuario autenticado perteneciente a un único Business (R-17).
class UserEntity extends Equatable {
  const UserEntity({
    required this.userId,
    required this.businessId,
    required this.email,
    required this.displayName,
    required this.role,
    this.isActive = true,
    this.invitationCodeId,
    required this.createdAt,
  });

  final String userId;
  final String businessId;
  final String email;
  final String displayName;
  final UserRole role;
  final bool isActive;
  final String? invitationCodeId;
  final DateTime createdAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isCashier => role == UserRole.cashier;

  @override
  List<Object?> get props => [
        userId,
        businessId,
        email,
        displayName,
        role,
        isActive,
        invitationCodeId,
        createdAt,
      ];
}
