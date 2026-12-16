import 'package:equatable/equatable.dart';

import 'business_entity.dart';
import 'user_entity.dart';

/// Sesión autenticada completa combinando usuario y negocio activo.
class AuthSessionEntity extends Equatable {
  const AuthSessionEntity({
    required this.user,
    required this.business,
  });

  final UserEntity user;
  final BusinessEntity business;

  @override
  List<Object?> get props => [user, business];
}
