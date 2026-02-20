class PurchaseModel {
  final int id;
  final String? vendorId;
  final num total;
  final num unpaidAmount;
  final String notes;
  final String date;

  PurchaseModel({
    required this.id,
    this.vendorId,
    required this.total,
    required this.unpaidAmount,
    required this.notes,
    required this.date,
  });

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    return PurchaseModel(
      id: json['id'],
      vendorId: json['vendorId'],
      total: json['total'],
      unpaidAmount: json['unpaid_amount'],
      notes: json['notes'],
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendorId': vendorId,
      'total': total,
      'unpaidAmount': unpaidAmount,
      'notes': notes,
      'date': date,
    };
  }
}
