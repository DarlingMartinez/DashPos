import '../entities/auth_session_entity.dart';
import '../entities/invitation_code_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterCashierUseCase {
  const RegisterCashierUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSessionEntity> call({
    required InvitationCodeEntity invitationCode,
    required String displayName,
    required String email,
    required String password,
  }) {
    return _repository.registerCashier(
      invitationCode: invitationCode,
      displayName: displayName,
      email: email,
      password: password,
    );
  }
}
