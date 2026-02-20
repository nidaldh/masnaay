class BankModel {
  final dynamic id;
  final String nameAr;

  BankModel({required this.id, required this.nameAr});

  factory BankModel.fromJson(Map<String, dynamic> json) {
    return BankModel(
      id: json['id'],
      nameAr: json['name_ar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
    };
  }
}
