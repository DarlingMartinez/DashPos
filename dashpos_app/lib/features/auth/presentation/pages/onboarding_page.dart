import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/brand_color_picker.dart';
import '../widgets/brand_header.dart';

/// SCR-03 — Registro de Negocio y Configuración Inicial de Marca (CU-01, R-22).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nitController = TextEditingController();
  final _logoUrlController = TextEditingController();

  String _selectedCurrency = AppStrings.defaultCurrency;
  String _primaryColorHex = AppColors.brandPrimarySwatches.first;
  String _secondaryColorHex = AppColors.brandSecondarySwatches.first;
  bool _obscurePassword = true;

  static const List<String> _currencies = <String>['COP', 'USD', 'MXN', 'EUR'];

  @override
  void dispose() {
    _businessNameController.dispose();
    _displayNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nitController.dispose();
    _logoUrlController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<AuthBloc>().add(
          AuthRegisterBusinessRequested(
            businessName: _businessNameController.text.trim(),
            displayName: _displayNameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            currency: _selectedCurrency,
            nit: _nitController.text.trim(),
            logoUrl: _logoUrlController.text.trim(),
            primaryColor: _primaryColorHex,
            secondaryColor: _secondaryColorHex,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final previewPrimary = AppColors.resolveBrandColor(
      _primaryColorHex,
      AppColors.primary,
    );
    final previewSecondary = AppColors.resolveBrandColor(
      _secondaryColorHex,
      AppColors.secondary,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear mi negocio'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.welcome),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final isLoading = state is AuthLoading;
                    final errorMessage = state is AuthError ? state.message : null;

                    return Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const BrandHeader(
                            title: 'Registra tu negocio',
                            subtitle:
                                'Configura tu espacio multi-tenant y personaliza la identidad de tus reportes.',
                            badgeText: 'Onboarding · Administrador',
                          ),
                          const SizedBox(height: 20),
                          if (errorMessage != null) ...[
                            AuthErrorBanner(message: errorMessage),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            controller: _businessNameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nombre del negocio *',
                              prefixIcon: Icon(Icons.store_outlined),
                            ),
                            validator: (value) {
                              if ((value?.trim() ?? '').length < 2) {
                                return 'Ingresa el nombre del negocio.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _displayNameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Tu nombre (Administrador) *',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) {
                              if ((value?.trim() ?? '').length < 2) {
                                return 'Ingresa tu nombre.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedCurrency,
                                  decoration: const InputDecoration(
                                    labelText: 'Moneda',
                                    prefixIcon: Icon(Icons.payments_outlined),
                                  ),
                                  items: _currencies
                                      .map(
                                        (currency) => DropdownMenuItem<String>(
                                          value: currency,
                                          child: Text(currency),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _selectedCurrency = value);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _nitController,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'NIT (opcional)',
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _logoUrlController,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'URL del logo (opcional)',
                              hintText: 'https://.../logo.png',
                              prefixIcon: Icon(Icons.image_outlined),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.neutral,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.palette_outlined,
                                      size: 18,
                                      color: AppColors.textPrimary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Identidad de Marca (Dashboards y PDF)',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontSize: 14),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                BrandColorPicker(
                                  label: 'Color primario',
                                  swatches: AppColors.brandPrimarySwatches,
                                  selectedHex: _primaryColorHex,
                                  fallbackColor: AppColors.primary,
                                  onSelected: (hex) {
                                    setState(() => _primaryColorHex = hex);
                                  },
                                ),
                                const SizedBox(height: 14),
                                BrandColorPicker(
                                  label: 'Color secundario',
                                  swatches: AppColors.brandSecondarySwatches,
                                  selectedHex: _secondaryColorHex,
                                  fallbackColor: AppColors.secondary,
                                  onSelected: (hex) {
                                    setState(() => _secondaryColorHex = hex);
                                  },
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: previewPrimary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Vista previa de cabecera',
                                        style: TextStyle(
                                          color: AppColors.surface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: previewSecondary,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          _selectedCurrency,
                                          style: const TextStyle(
                                            color: AppColors.surface,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Correo electrónico *',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty || !text.contains('@')) {
                                return 'Ingresa un correo electrónico válido.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => isLoading ? null : _submit(),
                            decoration: InputDecoration(
                              labelText: 'Contraseña *',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if ((value ?? '').length < 6) {
                                return 'La contraseña debe tener al menos 6 caracteres.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),
                          ElevatedButton(
                            onPressed: isLoading ? null : _submit,
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Crear negocio e ingresar'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
