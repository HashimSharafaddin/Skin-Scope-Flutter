import '../models/user.dart';

class LoginResponse {
  User? userObject;
  LoginResponse({required this.userObject});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    if (json['user_data'] == null) return LoginResponse(userObject: null);
    final userData = json['user_data'] is Map ? Map<String, dynamic>.from(json['user_data'] as Map) : <String, dynamic>{};
    return LoginResponse(userObject: User.fromJson(userData));
  }
}



