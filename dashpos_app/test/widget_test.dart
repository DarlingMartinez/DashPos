import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dashpos_app/core/constants/app_colors.dart';
import 'package:dashpos_app/core/router/app_router.dart';
import 'package:dashpos_app/core/router/app_routes.dart';
import 'package:dashpos_app/main.dart';

void main() {
  testWidgets('DashPosApp arranca en SCR-00 y navega a SCR-01', (
    WidgetTester tester,
  ) async {
    final appRouter = AppRouter();

    await tester.pumpWidget(DashPosApp(appRouter: appRouter));
    await tester.pumpAndSettle();

    expect(find.text('SCR-00'), findsOneWidget);

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('SCR-01'), findsOneWidget);
    expect(find.text('Tengo cuenta'), findsOneWidget);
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

  testWidgets('AppRouter redirige cajero fuera de rutas admin', (
    WidgetTester tester,
  ) async {
    final notifier = ValueNotifier<RouterAuthState>(
      const RouterAuthState(isAuthenticated: true, role: 'CASHIER'),
    );
    final appRouter = AppRouter(authNotifier: notifier);

    await tester.pumpWidget(DashPosApp(appRouter: appRouter));
    await tester.pumpAndSettle();

    appRouter.router.go(AppRoutes.adminInventory);
    await tester.pumpAndSettle();

    expect(find.text('SCR-15'), findsOneWidget);
  });
}
