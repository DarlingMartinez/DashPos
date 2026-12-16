import '../entities/auth_session_entity.dart';
import '../entities/invitation_code_entity.dart';

/// Contrato abstracto del módulo de autenticación (CU-01, CU-02, CU-04).
abstract class AuthRepository {
  Future<AuthSessionEntity?> getCurrentSession();

  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  });

  Future<AuthSessionEntity> registerBusiness({
    required String businessName,
    required String email,
    required String password,
    required String displayName,
    required String currency,
    String? nit,
    String? logoUrl,
    String? primaryColor,
    String? secondaryColor,
  });

  Future<InvitationCodeEntity> validateInvitationCode(String code);

  Future<AuthSessionEntity> registerCashier({
    required InvitationCodeEntity invitationCode,
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> logout();
}
