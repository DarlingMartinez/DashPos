import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_session_entity.dart';
import '../../domain/entities/invitation_code_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AuthSessionEntity?> getCurrentSession() async {
    try {
      return await _remoteDataSource.getCurrentSession();
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure('Error al verificar la sesión activa.');
    }
  }

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.login(email: email, password: password);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure('Error inesperado al iniciar sesión.');
    }
  }

  @override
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
  }) async {
    try {
      return await _remoteDataSource.registerBusiness(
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
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure('Error inesperado al registrar el negocio.');
    }
  }

  @override
  Future<InvitationCodeEntity> validateInvitationCode(String code) async {
    try {
      return await _remoteDataSource.validateInvitationCode(code);
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure('Error al validar el código de invitación.');
    }
  }

  @override
  Future<AuthSessionEntity> registerCashier({
    required InvitationCodeEntity invitationCode,
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.registerCashier(
        invitationCode: invitationCode,
        displayName: displayName,
        email: email,
        password: password,
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure('Error al registrar el cajero.');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure('Error al cerrar sesión.');
    }
  }
}
