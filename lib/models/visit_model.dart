class VisitModel {
  dynamic id;
  dynamic contactId;
  String? contactName;
  dynamic userId;
  String? userName;
  dynamic storeId;
  DateTime visitDate;
  String? notes;
  DateTime? createdAt;
  DateTime? updatedAt;

  VisitModel({
    this.id,
    required this.contactId,
    this.contactName,
    this.userId,
    this.userName,
    this.storeId,
    required this.visitDate,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory VisitModel.fromJson(Map<String, dynamic> json) {
    return VisitModel(
      id: json['id'],
      contactId: json['contact_id'],
      contactName: json['contact_name'],
      userId: json['user_id'],
      userName: json['user_name'],
      storeId: json['store_id'],
      visitDate: DateTime.parse(json['visit_date']),
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contact_id': contactId,
      'visit_date': _formatDateForApi(visitDate),
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }

  /// Format date as YYYY-MM-DD for API requests
  String _formatDateForApi(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get formatted visit date for display
  String getFormattedVisitDate() {
    return '${visitDate.year}-${visitDate.month.toString().padLeft(2, '0')}-${visitDate.day.toString().padLeft(2, '0')}';
  }

  /// Get formatted created date for display
  String? getFormattedCreatedDate() {
    if (createdAt == null) return null;
    return '${createdAt!.year}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}';
  }

  /// Create a copy with updated fields
  VisitModel copyWith({
    dynamic id,
    dynamic contactId,
    String? contactName,
    dynamic userId,
    String? userName,
    dynamic storeId,
    DateTime? visitDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VisitModel(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      contactName: contactName ?? this.contactName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      storeId: storeId ?? this.storeId,
      visitDate: visitDate ?? this.visitDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'VisitModel(id: $id, contactId: $contactId, contactName: $contactName, userName: $userName, visitDate: $visitDate, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VisitModel &&
        other.id == id &&
        other.contactId == contactId &&
        other.visitDate == visitDate;
  }

  @override
  int get hashCode {
    return id.hashCode ^ contactId.hashCode ^ visitDate.hashCode;
  }
}
