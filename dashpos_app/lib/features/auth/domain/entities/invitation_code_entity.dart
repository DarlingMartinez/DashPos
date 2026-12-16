import 'package:equatable/equatable.dart';

enum InvitationCodeStatus {
  pending('PENDING'),
  used('USED'),
  expired('EXPIRED');

  const InvitationCodeStatus(this.value);
  final String value;

  static InvitationCodeStatus fromValue(String? raw) {
    return InvitationCodeStatus.values.firstWhere(
      (e) => e.value == raw?.toUpperCase(),
      orElse: () => InvitationCodeStatus.expired,
    );
  }
}

/// Código de invitación de 8 caracteres para vincular cajeros (TTL 7 días - R-18).
class InvitationCodeEntity extends Equatable {
  const InvitationCodeEntity({
    required this.codeId,
    required this.businessId,
    required this.code,
    required this.generatedByAdminId,
    this.usedByUserId,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
  });

  final String codeId;
  final String businessId;
  final String code;
  final String generatedByAdminId;
  final String? usedByUserId;
  final InvitationCodeStatus status;
  final DateTime expiresAt;
  final DateTime createdAt;

  bool isUsableAt(DateTime now) =>
      status == InvitationCodeStatus.pending && expiresAt.isAfter(now);

  @override
  List<Object?> get props => [
        codeId,
        businessId,
        code,
        generatedByAdminId,
        usedByUserId,
        status,
        expiresAt,
        createdAt,
      ];
}
