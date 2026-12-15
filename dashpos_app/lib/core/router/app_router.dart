import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
        builder: (context, state) => ModuleScaffoldPage(
          screenId: 'SCR-00',
          title: 'DashPos',
          description: 'Verificación inicial de sesión y rol.',
          actions: [
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.welcome),
              child: const Text('Continuar'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => ModuleScaffoldPage(
          screenId: 'SCR-01',
          title: 'Bienvenido a DashPos',
          description:
              'Gestión comercial multi-tenant, inventario Estante/Trastienda, POS y Business Intelligence.',
          actions: [
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('Tengo cuenta'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.onboarding),
              child: const Text('Crear mi negocio'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.go(AppRoutes.registerCashier),
              child: const Text('Tengo un código de invitación'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => ModuleScaffoldPage(
          screenId: 'SCR-02',
          title: 'Iniciar Sesión',
          description: 'Acceso para Administradores y Cajeros.',
          actions: [
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.welcome),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => ModuleScaffoldPage(
          screenId: 'SCR-03',
          title: 'Registrar Negocio',
          description: 'Onboarding de negocio, moneda y colores de marca.',
          actions: [
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.welcome),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.registerCashier,
        builder: (context, state) => ModuleScaffoldPage(
          screenId: 'SCR-04',
          title: 'Registro de Cajero',
          description: 'Vinculación con código de invitación de 8 caracteres.',
          actions: [
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.welcome),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: AppRoutes.adminInventory,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-05',
          title: 'Inventario Principal',
          description: 'Stock dual (Estante/Trastienda) y rentabilidad.',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminProductForm,
        builder: (context, state) {
          final productId = state.uri.queryParameters['productId'];
          return ModuleScaffoldPage(
            screenId: 'SCR-06',
            title: productId == null ? 'Nuevo Producto' : 'Editar Producto',
            description: 'Formulario de catálogo y lote inicial.',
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
            description: 'Estadísticas y acciones del producto $productId.',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-10',
          title: 'Dashboard Analítico',
          description: 'KPIs configurables y gráficas inteligentes.',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminDashboardPdf,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-11',
          title: 'Previsualización PDF',
          description: 'Informe ejecutivo generado con ReportLab.',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminSettingsCashiers,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-13',
          title: 'Gestión de Cajeros',
          description: 'Lista de cajeros y generación de códigos de invitación.',
        ),
      ),
      GoRoute(
        path: AppRoutes.adminSettingsBusiness,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-14',
          title: 'Configuración del Negocio',
          description: 'Nombre, logo, moneda, branding e historial de cajeros.',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierPos,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-15',
          title: 'POS Principal',
          description: 'Escáner SKU y carrito de ventas.',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierPriceCheck,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-16',
          title: 'Price Check',
          description: 'Consulta rápida de precio sin afectar el carrito.',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierCheckout,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-17',
          title: 'Resumen de Venta',
          description: 'Confirmación o cancelación de venta.',
        ),
      ),
      GoRoute(
        path: AppRoutes.cashierTicket,
        builder: (context, state) {
          final saleId = state.uri.queryParameters['saleId'] ?? '';
          return ModuleScaffoldPage(
            screenId: 'SCR-18',
            title: 'Ticket Digital',
            description: 'Comprobante compartible de la venta $saleId.',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.cashierHistory,
        builder: (context, state) => const ModuleScaffoldPage(
          screenId: 'SCR-19',
          title: 'Historial de Ventas',
          description: 'Ventas recientes según período configurado.',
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
      if (isAdminRoute || isCashierRoute) {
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
