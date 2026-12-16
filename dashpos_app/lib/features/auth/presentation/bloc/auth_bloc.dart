import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/invitation_code_entity.dart';
import '../../domain/use_cases/get_current_session_use_case.dart';
import '../../domain/use_cases/login_use_case.dart';
import '../../domain/use_cases/logout_use_case.dart';
import '../../domain/use_cases/register_business_use_case.dart';
import '../../domain/use_cases/register_cashier_use_case.dart';
import '../../domain/use_cases/validate_invitation_code_use_case.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._getCurrentSessionUseCase,
    required this._loginUseCase,
    required this._registerBusinessUseCase,
    required this._validateInvitationCodeUseCase,
    required this._registerCashierUseCase,
    required this._logoutUseCase,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterBusinessRequested>(_onRegisterBusinessRequested);
    on<AuthValidateCodeRequested>(_onValidateCodeRequested);
    on<AuthRegisterCashierRequested>(_onRegisterCashierRequested);
    on<AuthResetCodeValidationRequested>(_onResetCodeValidation);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final GetCurrentSessionUseCase _getCurrentSessionUseCase;
  final LoginUseCase _loginUseCase;
  final RegisterBusinessUseCase _registerBusinessUseCase;
  final ValidateInvitationCodeUseCase _validateInvitationCodeUseCase;
  final RegisterCashierUseCase _registerCashierUseCase;
  final LogoutUseCase _logoutUseCase;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final session = await _getCurrentSessionUseCase();
      if (session == null) {
        emit(const AuthUnauthenticated());
      } else {
        emit(AuthAuthenticated(session));
      }
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
      emit(const AuthUnauthenticated());
    } catch (_) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final session = await _loginUseCase(
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(session));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(const AuthError('No fue posible iniciar sesión. Intenta de nuevo.'));
    }
  }

  Future<void> _onRegisterBusinessRequested(
    AuthRegisterBusinessRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final session = await _registerBusinessUseCase(
        businessName: event.businessName,
        displayName: event.displayName,
        email: event.email,
        password: event.password,
        currency: event.currency,
        nit: event.nit,
        logoUrl: event.logoUrl,
        primaryColor: event.primaryColor,
        secondaryColor: event.secondaryColor,
      );
      emit(AuthAuthenticated(session));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(
        const AuthError(
          'No fue posible registrar el negocio. Intenta de nuevo.',
        ),
      );
    }
  }

  Future<void> _onValidateCodeRequested(
    AuthValidateCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final validated = await _validateInvitationCodeUseCase(event.code);
      emit(AuthCodeValidated(validated));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(const AuthError('No fue posible validar el código de invitación.'));
    }
  }

  Future<void> _onRegisterCashierRequested(
    AuthRegisterCashierRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading(validatedCode: event.invitationCode));
    try {
      final session = await _registerCashierUseCase(
        invitationCode: event.invitationCode,
        displayName: event.displayName,
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(session));
    } on Failure catch (failure) {
      emit(
        AuthError(
          failure.message,
          validatedCode: event.invitationCode,
        ),
      );
    } catch (_) {
      emit(
        AuthError(
          'No fue posible completar el registro del cajero.',
          validatedCode: event.invitationCode,
        ),
      );
    }
  }

  void _onResetCodeValidation(
    AuthResetCodeValidationRequested event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthUnauthenticated());
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _logoutUseCase();
      emit(const AuthUnauthenticated());
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(const AuthError('No fue posible cerrar sesión.'));
    }
  }

  InvitationCodeEntity? get currentValidatedCode {
    final current = state;
    if (current is AuthCodeValidated) {
      return current.invitationCode;
    }
    if (current is AuthLoading) {
      return current.validatedCode;
    }
    if (current is AuthError) {
      return current.validatedCode;
    }
    return null;
  }
}
