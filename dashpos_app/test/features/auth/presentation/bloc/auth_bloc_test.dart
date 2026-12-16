import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dashpos_app/core/errors/failures.dart';
import 'package:dashpos_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:dashpos_app/features/auth/domain/entities/business_entity.dart';
import 'package:dashpos_app/features/auth/domain/entities/invitation_code_entity.dart';
import 'package:dashpos_app/features/auth/domain/entities/user_entity.dart';
import 'package:dashpos_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:dashpos_app/features/auth/domain/use_cases/get_current_session_use_case.dart';
import 'package:dashpos_app/features/auth/domain/use_cases/login_use_case.dart';
import 'package:dashpos_app/features/auth/domain/use_cases/logout_use_case.dart';
import 'package:dashpos_app/features/auth/domain/use_cases/register_business_use_case.dart';
import 'package:dashpos_app/features/auth/domain/use_cases/register_cashier_use_case.dart';
import 'package:dashpos_app/features/auth/domain/use_cases/validate_invitation_code_use_case.dart';
import 'package:dashpos_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dashpos_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:dashpos_app/features/auth/presentation/bloc/auth_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late AuthBloc authBloc;

  final now = DateTime(2026, 12, 15, 10, 0);
  final business = BusinessEntity(
    businessId: 'biz_001',
    name: 'Mercado Central',
    primaryColor: '#1E3A5F',
    secondaryColor: '#2E86AB',
    adminUserId: 'uid_admin',
    createdAt: now,
  );
  final adminUser = UserEntity(
    userId: 'uid_admin',
    businessId: 'biz_001',
    email: 'admin@mercado.com',
    displayName: 'Darling',
    role: UserRole.admin,
    createdAt: now,
  );
  final adminSession = AuthSessionEntity(user: adminUser, business: business);
  final invitationCode = InvitationCodeEntity(
    codeId: 'code_1',
    businessId: 'biz_001',
    code: 'AB12CD34',
    generatedByAdminId: 'uid_admin',
    status: InvitationCodeStatus.pending,
    expiresAt: now.add(const Duration(days: 7)),
    createdAt: now,
  );

  setUp(() {
    repository = _MockAuthRepository();
    authBloc = AuthBloc(
      getCurrentSessionUseCase: GetCurrentSessionUseCase(repository),
      loginUseCase: LoginUseCase(repository),
      registerBusinessUseCase: RegisterBusinessUseCase(repository),
      validateInvitationCodeUseCase: ValidateInvitationCodeUseCase(repository),
      registerCashierUseCase: RegisterCashierUseCase(repository),
      logoutUseCase: LogoutUseCase(repository),
    );
  });

  tearDown(() async {
    await authBloc.close();
  });

  blocTest<AuthBloc, AuthState>(
    'emite [AuthUnauthenticated] cuando no hay sesión previa',
    build: () {
      when(() => repository.getCurrentSession()).thenAnswer((_) async => null);
      return authBloc;
    },
    act: (bloc) => bloc.add(const AuthCheckRequested()),
    expect: () => [const AuthUnauthenticated()],
  );

  blocTest<AuthBloc, AuthState>(
    'emite [AuthLoading, AuthAuthenticated] al iniciar sesión exitosamente',
    build: () {
      when(
        () => repository.login(
          email: 'admin@mercado.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => adminSession);
      return authBloc;
    },
    act: (bloc) => bloc.add(
      const AuthLoginRequested(
        email: 'admin@mercado.com',
        password: 'password123',
      ),
    ),
    expect: () => [const AuthLoading(), AuthAuthenticated(adminSession)],
  );

  blocTest<AuthBloc, AuthState>(
    'emite [AuthLoading, AuthError] cuando las credenciales fallan',
    build: () {
      when(
        () => repository.login(
          email: 'admin@mercado.com',
          password: 'wrong',
        ),
      ).thenThrow(const AuthFailure('Correo o contraseña incorrectos'));
      return authBloc;
    },
    act: (bloc) => bloc.add(
      const AuthLoginRequested(
        email: 'admin@mercado.com',
        password: 'wrong',
      ),
    ),
    expect: () => [
      const AuthLoading(),
      const AuthError('Correo o contraseña incorrectos'),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'emite [AuthLoading, AuthCodeValidated] cuando el código es válido',
    build: () {
      when(() => repository.validateInvitationCode('AB12CD34'))
          .thenAnswer((_) async => invitationCode);
      return authBloc;
    },
    act: (bloc) => bloc.add(const AuthValidateCodeRequested('AB12CD34')),
    expect: () => [const AuthLoading(), AuthCodeValidated(invitationCode)],
  );

  blocTest<AuthBloc, AuthState>(
    'conserva validatedCode si falla el registro del cajero',
    build: () {
      when(
        () => repository.registerCashier(
          invitationCode: invitationCode,
          displayName: 'Carlos Cajero',
          email: 'carlos@mercado.com',
          password: 'password123',
        ),
      ).thenThrow(const AuthFailure('Este correo ya tiene una cuenta'));
      return authBloc;
    },
    act: (bloc) => bloc.add(
      AuthRegisterCashierRequested(
        invitationCode: invitationCode,
        displayName: 'Carlos Cajero',
        email: 'carlos@mercado.com',
        password: 'password123',
      ),
    ),
    expect: () => [
      AuthLoading(validatedCode: invitationCode),
      AuthError(
        'Este correo ya tiene una cuenta',
        validatedCode: invitationCode,
      ),
    ],
  );

  test('InvitationCodeEntity valida expiración y estado PENDING (R-18)', () {
    expect(invitationCode.isUsableAt(now.add(const Duration(days: 3))), isTrue);
    expect(invitationCode.isUsableAt(now.add(const Duration(days: 8))), isFalse);
  });
}
