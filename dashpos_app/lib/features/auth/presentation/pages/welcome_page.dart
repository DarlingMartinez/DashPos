import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';

/// SCR-01 — Bienvenida / Landing responsive (Mobile + Web).
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 760;
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(flex: 6, child: _WelcomeHero()),
                        const SizedBox(width: 32),
                        Expanded(
                          flex: 5,
                          child: _WelcomeActionsCard(),
                        ),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _WelcomeHero(),
                      const SizedBox(height: 24),
                      _WelcomeActionsCard(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'POS + Inventario Dual + BI Analítico',
            style: TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.point_of_sale_rounded,
                color: AppColors.surface,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Text(
              'DashPos',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 32,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Controla tu tienda en tiempo real y toma decisiones con datos reales.',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                height: 1.3,
              ),
        ),
        const SizedBox(height: 18),
        const _FeatureBullet(
          icon: Icons.inventory_2_outlined,
          title: 'Inventario Estante vs. Trastienda',
          subtitle:
              'Separa el stock visible en caja de tu bodega y controla lotes de compra.',
        ),
        const SizedBox(height: 12),
        const _FeatureBullet(
          icon: Icons.qr_code_scanner_rounded,
          title: 'Punto de Venta ágil por rol',
          subtitle:
              'Escaneo SKU, ticket digital compartible y acceso exclusivo para cajeros.',
        ),
        const SizedBox(height: 12),
        const _FeatureBullet(
          icon: Icons.insights_rounded,
          title: 'Dashboard Inteligente en Python',
          subtitle:
              'KPIs comparativos, Smart Insights automáticos, Plotly y reportes PDF.',
        ),
      ],
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  const _FeatureBullet({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.secondary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WelcomeActionsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Comenzar',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Elige cómo deseas ingresar a DashPos.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.login),
              icon: const Icon(Icons.login_rounded),
              label: const Text('Tengo cuenta'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.onboarding),
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Crear mi negocio'),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => context.go(AppRoutes.registerCashier),
              icon: const Icon(Icons.vpn_key_outlined),
              label: const Text('Tengo un código de invitación'),
            ),
          ],
        ),
      ),
    );
  }
}
