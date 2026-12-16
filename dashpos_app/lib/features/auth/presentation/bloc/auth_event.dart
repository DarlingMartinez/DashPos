import 'package:equatable/equatable.dart';

import '../../domain/entities/invitation_code_entity.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterBusinessRequested extends AuthEvent {
  const AuthRegisterBusinessRequested({
    required this.businessName,
    required this.displayName,
    required this.email,
    required this.password,
    required this.currency,
    this.nit,
    this.logoUrl,
    this.primaryColor,
    this.secondaryColor,
  });

  final String businessName;
  final String displayName;
  final String email;
  final String password;
  final String currency;
  final String? nit;
  final String? logoUrl;
  final String? primaryColor;
  final String? secondaryColor;

  @override
  List<Object?> get props => [
        businessName,
        displayName,
        email,
        password,
        currency,
        nit,
        logoUrl,
        primaryColor,
        secondaryColor,
      ];
}

class AuthValidateCodeRequested extends AuthEvent {
  const AuthValidateCodeRequested(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

class AuthRegisterCashierRequested extends AuthEvent {
  const AuthRegisterCashierRequested({
    required this.invitationCode,
    required this.displayName,
    required this.email,
    required this.password,
  });

  final InvitationCodeEntity invitationCode;
  final String displayName;
  final String email;
  final String password;

  @override
  List<Object?> get props => [invitationCode, displayName, email, password];
}

class AuthResetCodeValidationRequested extends AuthEvent {
  const AuthResetCodeValidationRequested();
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
