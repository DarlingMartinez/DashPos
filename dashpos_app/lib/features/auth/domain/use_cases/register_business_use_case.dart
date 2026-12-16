import '../entities/auth_session_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterBusinessUseCase {
  const RegisterBusinessUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSessionEntity> call({
    required String businessName,
    required String email,
    required String password,
    required String displayName,
    required String currency,
    String? nit,
    String? logoUrl,
    String? primaryColor,
    String? secondaryColor,
  }) {
    return _repository.registerBusiness(
      businessName: businessName,
      email: email,
      password: password,
      displayName: displayName,
      currency: currency,
      nit: nit,
      logoUrl: logoUrl,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
    );
  }
}
