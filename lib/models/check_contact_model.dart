class CheckContactModel {
  final dynamic id;
  final String name;

  CheckContactModel({
    required this.id,
    required this.name,
  });

  factory CheckContactModel.fromJson(Map<String, dynamic> json) {
    return CheckContactModel(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
} 