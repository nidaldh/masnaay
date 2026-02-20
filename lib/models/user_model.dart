enum UserType {
  admin('admin'),
  user('user');

  const UserType(this.code);

  final String code;

  String get value {
    switch (this) {
      case UserType.admin:
        return 'admin';
      case UserType.user:
        return 'user';
    }
  }

  String get displayName {
    switch (this) {
      case UserType.admin:
        return 'Admin';
      case UserType.user:
        return 'User';
    }
  }

  static UserType fromString(String value) {
    switch (value) {
      case 'admin':
        return UserType.admin;
      case 'user':
      default:
        return UserType.user;
    }
  }
}

class UserModel {
  final String name;
  final String mobileNumber;
  final UserType userType;

  UserModel({
    required this.name,
    required this.mobileNumber,
    this.userType = UserType.user,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'],
      mobileNumber: json['mobile_number'],
      userType: UserType.fromString(json['user_type'] ?? 'user'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobile_number': mobileNumber,
      'user_type': userType.code,
    };
  }
}
