import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/entities/invitation_code_entity.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/brand_header.dart';

/// SCR-04 — Registro de Cajero mediante código de invitación (CU-04, IF-06).
class RegisterCashierPage extends StatefulWidget {
  const RegisterCashierPage({super.key});

  @override
  State<RegisterCashierPage> createState() => _RegisterCashierPageState();
}

class _RegisterCashierPageState extends State<RegisterCashierPage> {
  final _codeFormKey = GlobalKey<FormState>();
  final _accountFormKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateCode() {
    if (!(_codeFormKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<AuthBloc>().add(
          AuthValidateCodeRequested(_codeController.text.trim().toUpperCase()),
        );
  }

  void _registerCashier(InvitationCodeEntity code) {
    if (!(_accountFormKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<AuthBloc>().add(
          AuthRegisterCashierRequested(
            invitationCode: code,
            displayName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Cajero'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.welcome),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final isLoading = state is AuthLoading;
                    final errorMessage = state is AuthError ? state.message : null;
                    final validatedCode =
                        context.read<AuthBloc>().currentValidatedCode;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const BrandHeader(
                          title: 'Únete como Cajero',
                          subtitle:
                              'Ingresa el código de 8 caracteres generado por tu administrador.',
                          badgeText: 'Invitación · Punto de Venta',
                        ),
                        const SizedBox(height: 20),
                        if (errorMessage != null) ...[
                          AuthErrorBanner(message: errorMessage),
                          const SizedBox(height: 16),
                        ],
                        if (validatedCode == null)
                          _buildCodeStep(isLoading)
                        else
                          _buildAccountStep(validatedCode, isLoading),
                      ],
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

  Widget _buildCodeStep(bool isLoading) {
    return Form(
      key: _codeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _codeController,
            maxLength: 8,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Código de invitación (8 caracteres)',
              hintText: 'Ej: AB12CD34',
              prefixIcon: Icon(Icons.vpn_key_outlined),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.length != 8) {
                return 'El código debe tener exactamente 8 caracteres.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: isLoading ? null : _validateCode,
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Validar código'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountStep(InvitationCodeEntity code, bool isLoading) {
    return Form(
      key: _accountFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Código verificado: ${code.code}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          context.read<AuthBloc>().add(
                                const AuthResetCodeValidationRequested(),
                              );
                        },
                  child: const Text('Cambiar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Tu nombre completo',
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
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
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
            onFieldSubmitted: (_) => isLoading ? null : _registerCashier(code),
            decoration: InputDecoration(
              labelText: 'Contraseña',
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
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: isLoading ? null : () => _registerCashier(code),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Completar registro'),
          ),
        ],
      ),
    );
  }
}
