import '../entities/invitation_code_entity.dart';
import '../repositories/auth_repository.dart';

class ValidateInvitationCodeUseCase {
  const ValidateInvitationCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<InvitationCodeEntity> call(String code) {
    return _repository.validateInvitationCode(code);
  }
}
