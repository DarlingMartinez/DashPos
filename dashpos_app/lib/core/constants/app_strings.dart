/// Constantes globales de dominio y UI para DashPos.
abstract final class AppStrings {
  static const String appName = 'DashPos';
  static const String defaultCurrency = 'COP';
  static const String defaultDeletionReason = 'No registra';

  // Roles del sistema (DATA_MINDMAP.md)
  static const String roleAdmin = 'ADMIN';
  static const String roleCashier = 'CASHIER';

  // Ubicaciones de stock (DOMAIN_LOGIC.md)
  static const String locationEstante = 'ESTANTE';
  static const String locationTrastienda = 'TRASTIENDA';

  // Períodos de historial de cajero
  static const String periodDay = 'DAY';
  static const String periodWeek = 'WEEK';
  static const String periodMonth = 'MONTH';
}
