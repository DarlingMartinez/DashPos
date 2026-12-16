import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dashpos_app/core/constants/app_colors.dart';
import 'package:dashpos_app/core/router/app_router.dart';
import 'package:dashpos_app/core/router/app_routes.dart';
import 'package:dashpos_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:dashpos_app/features/auth/domain/entities/business_entity.dart';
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
import 'package:dashpos_app/main.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

AuthBloc _createTestAuthBloc(AuthRepository repository) {
  return AuthBloc(
    getCurrentSessionUseCase: GetCurrentSessionUseCase(repository),
    loginUseCase: LoginUseCase(repository),
    registerBusinessUseCase: RegisterBusinessUseCase(repository),
    validateInvitationCodeUseCase: ValidateInvitationCodeUseCase(repository),
    registerCashierUseCase: RegisterCashierUseCase(repository),
    logoutUseCase: LogoutUseCase(repository),
  );
}

void main() {
  testWidgets('DashPosApp muestra WelcomePage y navega a LoginPage', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _MockAuthRepository();
    when(() => repo.getCurrentSession()).thenAnswer((_) async => null);
    final authBloc = _createTestAuthBloc(repo)..add(const AuthCheckRequested());
    addTearDown(authBloc.close);

    await tester.pumpWidget(DashPosApp(authBloc: authBloc));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('DashPos'), findsOneWidget);
    expect(find.text('Tengo cuenta'), findsOneWidget);

    await tester.tap(find.text('Tengo cuenta'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Ingresa a tu cuenta'), findsOneWidget);
  });

  test('AppColors resuelve branding personalizado y usa fallback seguro', () {
    expect(
      AppColors.resolveBrandColor('#2E86AB', AppColors.primary),
      const Color(0xFF2E86AB),
    );
    expect(
      AppColors.resolveBrandColor('invalido', AppColors.primary),
      AppColors.primary,
    );
  });

  testWidgets('AppRouter redirige cajero fuera de rutas admin hacia POS', (
    WidgetTester tester,
  ) async {
    final repo = _MockAuthRepository();
    final now = DateTime(2026, 12, 15);
    final session = AuthSessionEntity(
      user: UserEntity(
        userId: 'u-1',
        businessId: 'b-1',
        email: 'cajero@dashpos.com',
        displayName: 'Cajero Test',
        role: UserRole.cashier,
        createdAt: now,
      ),
      business: BusinessEntity(
        businessId: 'b-1',
        name: 'Tienda Demo',
        adminUserId: 'admin-1',
        createdAt: now,
      ),
    );
    when(() => repo.getCurrentSession()).thenAnswer((_) async => session);

    final authBloc = _createTestAuthBloc(repo)..add(const AuthCheckRequested());
    addTearDown(authBloc.close);
    final appRouter = AppRouter(
      authNotifier: ValueNotifier<RouterAuthState>(
        const RouterAuthState(isAuthenticated: true, role: 'CASHIER'),
      ),
    );

    await tester.pumpWidget(
      DashPosApp(authBloc: authBloc, appRouter: appRouter),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    appRouter.router.go(AppRoutes.adminInventory);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('SCR-15'), findsOneWidget);
  });
}
