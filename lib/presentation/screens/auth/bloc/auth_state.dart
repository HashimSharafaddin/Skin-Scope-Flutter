part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}



final class AuthInitial extends AuthState {}


class AuthLoading extends AuthState {
  final bool isLoading;
  AuthLoading({required this.isLoading});

  // @override
  // List<Object?> get props => [isLoading];
}


class UserAuthenticationError extends AuthState {
  final String error;
  UserAuthenticationError({required this.error});

  // @override
  // List<Object?> get props => [error];

  @override
  String toString() => ' IsDataError { error: $error }';
}


final class UserRegisteredSuccessful extends AuthState {
  final User userModel;
  const UserRegisteredSuccessful({required this.userModel});

  // @override
  // List<Object?> get props => [userModel];
}



final class UserLoginSuccessful extends AuthState {
  final User userModel;
  UserLoginSuccessful({required this.userModel});

  // @override
  // List<Object?> get props => [userModel];
}

