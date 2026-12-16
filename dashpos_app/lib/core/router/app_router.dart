import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/register_cashier_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../constants/app_strings.dart';
import 'app_routes.dart';
import 'module_scaffold_page.dart';

/// Estado mínimo de sesión consumido por las guardas de [AppRouter].
@immutable
class RouterAuthState {
  const RouterAuthState({
    this.isAuthenticated = false,
    this.isChecking = false,
    this.role,
  });

  final bool isAuthenticated;
  final bool isChecking;
  final String? role;

  bool get isAdmin => role == AppStrings.roleAdmin;
  bool get isCashier => role == AppStrings.roleCashier;
}

/// Configuración central de navegación con guardas de rol (10-auth-security.md).
class AppRouter {
  AppRouter({
    ValueNotifier<RouterAuthState>? authNotifier,
  }) : authNotifier =
            authNotifier ?? ValueNotifier<RouterAuthState>(const RouterAuthState());

  final ValueNotifier<RouterAuthState> authNotifier;

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authNotifier,
    redirect: _guardRoute,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.registerCashier,
        builder: (context, state) => const RegisterCashierPage(),
      ),
      GoRoute(
        path: AppRoutes.adminInventory,
        builder: (context, state) => _AuthenticatedPlaceholderPage(
          screenId: 'SCR-05',
          title: 'Inventario Principal',
          description:
              'Sesión de Administrador activa. El módulo de inventario (Estante/Trastienda) se construirá en el Hito 4.3.',
          quickRoutes: [
            OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.adminDashboard),
              icon: const Icon(Icons.insights_outlined),
              label: const Text('Ir a Dashboard (SCR-10)'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.adminSettingsCashiers),
              icon: const Icon(Icons.group_outlined),
              label: const Text('Gestión de Cajeros (SCR-13)'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.adminProductForm,
        builder: (context, state) {
          final productId = state.uri.queryParameters['productId'];
          return ModuleScaffoldPage(
            screenId: 'SCR-06',
            title: productId == null ? 'Nuevo Producto' : 'Editar Producto',
            description: 'Formulario de catálogo y lote inicial (Hito 4.3).',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.adminProductDetail,
        builder: (context, state) {
          final productId = state.pathParameters['id'] ?? '';
          return ModuleScaffoldPage(
            screenId: 'SCR-07',
            title: 'Detalle de Producto',
            description: 'Estadísticas y acciones del producto $productId (Hito 4.3).',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (context, state) => ModuleScaffoldPage(
          screenId: 'SCR-10',
          title: 'Dashboard Analítico',
          description:
              'Centro inteligente (Smart Insights, KPIs comparativos y Plotly) planificado para Hito 4.5.',
          actions: [
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.adminInventory),
              child: const Text('Volver a Inventario'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.adminDashboardPdf,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-11',
          title: 'Previsualización PDF',
          description: 'Informe ejecutivo generado con ReportLab (Hito 4.5).',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminSettingsCashiers,
        builder: (context, state) => ModuleScaffoldPage(
          screenId: 'SCR-13',
          title: 'Gestión de Cajeros',
          description: 'Lista de cajeros y generación de códigos (Hito 4.5).',
          actions: [
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.adminInventory),
              child: const Text('Volver a Inventario'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.adminSettingsBusiness,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-14',
          title: 'Configuración del Negocio',
          description: 'Nombre, logo, moneda, branding e historial de cajeros (Hito 4.5).',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierPos,
        builder: (context, state) => const _AuthenticatedPlaceholderPage(
          screenId: 'SCR-15',
          title: 'POS Principal',
          description:
              'Sesión de Cajero activa. El escáner SKU y carrito editable se construirán en el Hito 4.4.',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierPriceCheck,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-16',
          title: 'Price Check',
          description: 'Consulta rápida de precio sin afectar el carrito (Hito 4.4).',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierCheckout,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-17',
          title: 'Resumen de Venta',
          description: 'Confirmación o cancelación de venta (Hito 4.4).',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierTicket,
        builder: (context, state) {
          final saleId = state.uri.queryParameters['saleId'] ?? '';
          return ModuleScaffoldPage(
            screenId: 'SCR-18',
            title: 'Ticket Digital',
            description: 'Comprobante compartible de la venta $saleId (Hito 4.4).',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.cashierHistory,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-19',
          title: 'Historial de Ventas',
          description: 'Ventas recientes según período configurado (Hito 4.4).',
        ),
      ),
    ],
  );

  String? _guardRoute(BuildContext context, GoRouterState state) {
    final session = authNotifier.value;
    if (session.isChecking) {
      return null;
    }

    final location = state.matchedLocation;
    final isAdminRoute = location.startsWith('/admin');
    final isCashierRoute = location.startsWith('/cashier');
    final isAuthRoute = location == AppRoutes.splash ||
        location == AppRoutes.welcome ||
        location == AppRoutes.login ||
        location == AppRoutes.onboarding ||
        location == AppRoutes.registerCashier;

    if (!session.isAuthenticated) {
      if (isAdminRoute || isCashierRoute || location == AppRoutes.splash) {
        return AppRoutes.welcome;
      }
      return null;
    }

    if (session.isCashier && (isAdminRoute || isAuthRoute)) {
      return AppRoutes.cashierPos;
    }

    if (session.isAdmin && (isCashierRoute || isAuthRoute)) {
      return AppRoutes.adminInventory;
    }

    return null;
  }
}

class _AuthenticatedPlaceholderPage extends StatelessWidget {
  const _AuthenticatedPlaceholderPage({
    required this.screenId,
    required this.title,
    required this.description,
    this.quickRoutes = const <Widget>[],
  });

  final String screenId;
  final String title;
  final String description;
  final List<Widget> quickRoutes;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final sessionInfo = authState is AuthAuthenticated
        ? '\nNegocio: ${authState.session.business.name} · Rol: ${authState.session.user.role.value} (${authState.session.user.displayName})'
        : '';

    return ModuleScaffoldPage(
      screenId: screenId,
      title: title,
      description: '$description$sessionInfo',
      actions: [
        ...quickRoutes,
        if (quickRoutes.isNotEmpty) const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            context.read<AuthBloc>().add(const AuthLogoutRequested());
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}
