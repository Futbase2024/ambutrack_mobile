import 'package:equatable/equatable.dart';

import '../../../../core/datasources/auth/entities/auth_user_entity.dart';

/// Estados del AuthBloc
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial - Verificando sesión
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Estado de carga (durante login/logout)
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Estado autenticado - Usuario logueado
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final AuthUserEntity user;

  @override
  List<Object?> get props => [user];
}

/// Estado no autenticado - Sin sesión
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Estado de error
class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
