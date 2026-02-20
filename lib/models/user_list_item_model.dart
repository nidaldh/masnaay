class UserListItemModel {
  final int id;
  final String name;

  UserListItemModel({
    required this.id,
    required this.name,
  });

  factory UserListItemModel.fromJson(Map<String, dynamic> json) {
    return UserListItemModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
