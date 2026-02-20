class PurchasesListItemModel {
  final int id;
  final String contactName;
  final num total;
  final num? discount;
  final String? notes;
  final DateTime date;
  final dynamic contactId;

  PurchasesListItemModel({
    required this.id,
    required this.contactName,
    required this.total,
    this.discount,
    this.notes,
    required this.date,
    required this.contactId,
  });

  factory PurchasesListItemModel.fromJson(Map<String, dynamic> json) {
    return PurchasesListItemModel(
      id: json['id'],
      contactName: json['contact_name'],
      total: json['total'] ?? 0,
      discount: json['discount'] ?? 0,
      notes: json['notes'],
      date: DateTime.parse(json['date']),
      contactId: json['contact_id'],
    );
  }
}
