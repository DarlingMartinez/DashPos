/// Contrato maestro de rutas de DashPos (Capa 0 - SCREEN_FLOW.md).
abstract final class AppRoutes {
  // Públicas / Auth
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String registerCashier = '/register-cashier';

  // Administrador
  static const String adminInventory = '/admin/inventory';
  static const String adminProductForm = '/admin/product/form';
  static const String adminProductDetail = '/admin/product/:id';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminDashboardPdf = '/admin/dashboard/pdf';
  static const String adminSettingsCashiers = '/admin/settings/cashiers';
  static const String adminSettingsBusiness = '/admin/settings/business';

  // Cajero
  static const String cashierPos = '/cashier/pos';
  static const String cashierPriceCheck = '/cashier/price-check';
  static const String cashierCheckout = '/cashier/checkout';
  static const String cashierTicket = '/cashier/ticket';
  static const String cashierHistory = '/cashier/history';

  static String adminProductDetailPath(String productId) =>
      '/admin/product/$productId';
}
