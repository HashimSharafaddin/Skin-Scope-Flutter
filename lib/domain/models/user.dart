class User {
  final String userId;
  final String? name;
  final String? email;
  final String? age;
  final String? token;
  final String? gender;
  final String? skinType;
  /// Relative path from server, e.g. `userImages/abc.jpg` (under `/media/`).
  final String? profileImage;

  User({
    required this.userId,
    this.name,
    this.email,
    this.age,
    this.token,
    this.gender,
    this.skinType,
    this.profileImage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['id']?.toString() ?? '',
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      age: json['age']?.toString(),
      token: json['token']?.toString(),
      gender: json['gender']?.toString(),
      skinType: json['skin_type']?.toString(),
      profileImage: json['profile_image']?.toString() ?? json['profileImage']?.toString(),
    );
  }
}
