class PermissionModel {
  final dynamic id;
  final String name;
  final String value;
  final String description;

  PermissionModel({
    required this.id,
    required this.name,
    required this.value,
    required this.description,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: json['id'] as int,
      name: json['name'] as String,
      value: json['value'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'description': description,
    };
  }
}
