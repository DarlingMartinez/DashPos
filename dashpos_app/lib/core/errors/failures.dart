import 'package:equatable/equatable.dart';

/// Jerarquía base de fallos de dominio en DashPos (09-error-handling.md).
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Ocurrió un error en el servidor']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Verifica tu conexión a internet']);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class InventoryFailure extends Failure {
  const InventoryFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
