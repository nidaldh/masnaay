import 'package:mahaly/utils/number_formatter.dart';

enum ContactType {
  customer('customer'),
  vendor('vendor');

  final String code;

  const ContactType(this.code);

  static ContactType fromCode(String? code) {
    if (code == 'customer') {
      return ContactType.customer;
    }
    return ContactType.vendor;
  }
}

enum BalanceType {
  credit,
  debt;

  const BalanceType();
}

class ContactModel {
  dynamic id;
  String name;
  String phone;
  ContactType type;
  String? cityName;
  dynamic cityId;
  String? areaName;
  dynamic areaId;
  String? address;

  // Offline-specific fields (following ProductModel pattern)
  String? localId; // For offline-created contacts
  DateTime? createdAt;
  DateTime? updatedAt;
  DateTime? lastSyncedAt;
  bool needsSync;
  bool isOfflineOnly;
  String syncStatus;

  // Private variable for balance (negative = credit, positive = debit)
  num _balance;
  BalanceType balanceType = BalanceType.credit;

  num get balance => _balance;

  bool get hasCredit => _balance < 0;

  bool get hasDebit => _balance > 0;

  num get creditAmount => _balance < 0 ? _balance.abs() : 0;

  num get debitAmount => _balance > 0 ? _balance : 0;

  ContactModel({
    this.id,
    required this.name,
    required this.phone,
    num balance = 0,
    required this.type,
    this.cityName,
    this.cityId,
    this.areaName,
    this.areaId,
    this.address,
    // Offline fields with defaults
    this.localId,
    this.createdAt,
    this.updatedAt,
    this.lastSyncedAt,
    this.needsSync = false,
    this.isOfflineOnly = false,
    this.syncStatus = 'synced',
  }) : _balance = balance {
    if (balance <= 0) {
      balanceType = BalanceType.credit;
    } else {
      balanceType = BalanceType.debt;
    }
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      balance: NumExt.fromString(json['balance']),
      type: ContactType.fromCode(json['type']),
      cityName: json['city_name'],
      cityId: json['city_id'],
      areaName: json['area_name'],
      areaId: json['area_id'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toMap({num? balance}) {
    return {
      'name': name,
      'phone': phone,
      'type': type.code,
      'city_id': cityId,
      'area_id': areaId,
      'address': address,
      if (balance != null) 'balance': balance,
    };
  }

  /// SQLite serialization (following ProductModel pattern)
  Map<String, dynamic> toSqliteMap() {
    return {
      'id': id?.toString(),
      'local_id': localId,
      'name': name,
      'phone': phone,
      'type': type.code,
      'city_name': cityName,
      'city_id': cityId?.toString(),
      'area_name': areaName,
      'area_id': areaId?.toString(),
      'address': address,
      'balance': _balance,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'last_synced_at': lastSyncedAt?.toIso8601String(),
      'needs_sync': needsSync ? 1 : 0,
      'is_offline_only': isOfflineOnly ? 1 : 0,
      'sync_status': syncStatus,
    };
  }

  /// Factory constructor for SQLite data (following ProductModel pattern)
  factory ContactModel.fromSqliteMap(Map<String, dynamic> map) {
    final contact = ContactModel(
      id: map['id'],
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      balance: NumExt.fromString(map['balance']),
      type: ContactType.fromCode(map['type']),
      cityName: map['city_name'],
      cityId: map['city_id'],
      areaName: map['area_name'],
      areaId: map['area_id'],
      address: map['address'],
      localId: map['local_id'],
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
      lastSyncedAt: map['last_synced_at'] != null
          ? DateTime.tryParse(map['last_synced_at'])
          : null,
      needsSync: map['needs_sync'] == 1,
      isOfflineOnly: map['is_offline_only'] == 1,
      syncStatus: map['sync_status'] ?? 'synced',
    );
    return contact;
  }

  /// Validation for offline operations
  bool isValidForOffline() {
    return name.trim().isNotEmpty && phone.trim().isNotEmpty;
  }

  /// Get validation errors
  List<String> getValidationErrors() {
    final errors = <String>[];
    if (name.trim().isEmpty) {
      errors.add('Contact name is required');
    }
    if (phone.trim().isEmpty) {
      errors.add('Contact phone is required');
    }
    return errors;
  }

  /// Check if contact has conflicts with another contact
  bool hasConflictWith(ContactModel other) {
    // Check if any critical fields differ
    return name != other.name ||
        phone != other.phone ||
        type != other.type ||
        address != other.address ||
        cityId != other.cityId ||
        areaId != other.areaId ||
        _balance != other._balance;
  }

  /// Merge with another contact for conflict resolution
  ContactModel mergeWith(ContactModel other) {
    // Use the most recently updated data
    final useOther = other.updatedAt != null &&
        (updatedAt == null || other.updatedAt!.isAfter(updatedAt!));

    return ContactModel(
      id: id ?? other.id,
      name: useOther ? other.name : name,
      phone: useOther ? other.phone : phone,
      balance: useOther ? other._balance : _balance,
      type: useOther ? other.type : type,
      cityName: useOther ? other.cityName : cityName,
      cityId: useOther ? other.cityId : cityId,
      areaName: useOther ? other.areaName : areaName,
      areaId: useOther ? other.areaId : areaId,
      address: useOther ? other.address : address,
      localId: localId ?? other.localId,
      createdAt: createdAt ?? other.createdAt,
      updatedAt: useOther
          ? other.updatedAt
          : (updatedAt != null && other.updatedAt != null)
              ? (updatedAt!.isAfter(other.updatedAt!)
                  ? updatedAt
                  : other.updatedAt)
              : updatedAt ?? other.updatedAt,
      lastSyncedAt: lastSyncedAt != null && other.lastSyncedAt != null
          ? (lastSyncedAt!.isAfter(other.lastSyncedAt!)
              ? lastSyncedAt
              : other.lastSyncedAt)
          : lastSyncedAt ?? other.lastSyncedAt,
      needsSync: needsSync || other.needsSync,
      isOfflineOnly: isOfflineOnly && other.isOfflineOnly,
      syncStatus: needsSync || other.needsSync ? 'pending' : 'synced',
    );
  }
}

class ContactOrderModel {
  dynamic id;
  double total;
  num paidAmount;
  DateTime createdOn;

  ContactOrderModel({
    required this.id,
    required this.total,
    required this.paidAmount,
    required this.createdOn,
  });

  Map<String, dynamic> toMap() {
    return {
      'total': total,
      'paidAmount': paidAmount,
      'createdOn': createdOn,
    };
  }
}
