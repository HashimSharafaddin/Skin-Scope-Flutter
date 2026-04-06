part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class RegisterNewUserEvent extends AuthEvent {
  final String email;
  final String name;
  final String age;
  final String gender;
  final String skinType;
  final String password;

  const RegisterNewUserEvent({
    required this.email,
    required this.name,
    required this.age,
    required this.gender,
    required this.skinType,
    required this.password,
  });
}

class LoginUserEvent extends AuthEvent {
  final String email;
  final String password;
  const LoginUserEvent({required this.email, required this.password});
}

class EditUserDataEvent extends AuthEvent {
  final String? email;
  final String? name;
  final String? password;
  final String? newPassword;
  final String? age;

  const EditUserDataEvent({
    this.email,
    this.name,
    this.password,
    this.newPassword,
    this.age,
  });
}

class UploadProfileImageEvent extends AuthEvent {
  final String imagePath;
  final String fileName;

  const UploadProfileImageEvent({
    required this.imagePath,
    required this.fileName,
  });
}
