import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_session_entity.dart';
import '../../domain/entities/invitation_code_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading({this.validatedCode});

  final InvitationCodeEntity? validatedCode;

  @override
  List<Object?> get props => [validatedCode];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthCodeValidated extends AuthState {
  const AuthCodeValidated(this.invitationCode);

  final InvitationCodeEntity invitationCode;

  @override
  List<Object?> get props => [invitationCode];
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);

  final AuthSessionEntity session;

  @override
  List<Object?> get props => [session];
}

class AuthError extends AuthState {
  const AuthError(
    this.message, {
    this.validatedCode,
  });

  final String message;
  final InvitationCodeEntity? validatedCode;

  @override
  List<Object?> get props => [message, validatedCode];
}
