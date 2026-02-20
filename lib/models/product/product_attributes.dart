enum FieldType { text, double, integer, dropdown, boolean, date }

extension FieldTypeExtension on FieldType {
  String get arabicLabel {
    switch (this) {
      case FieldType.text:
        return 'نصي';
      case FieldType.dropdown:
        return 'قائمة منسدلة';
      case FieldType.date:
        return 'تاريخ';
      case FieldType.double:
        return 'رقم عشري';
      case FieldType.integer:
        return 'رقم صحيح';
      case FieldType.boolean:
        return 'صح أو خطأ';
    }
  }
}

class ProductAttribute {
  String key;
  String name;
  FieldType type;
  bool isMandatory;
  bool isFilterable;
  bool isOld;
  bool showInTable;
  bool showInMobile;
  bool showInInvoice;
  bool isVariationAttribute;

  ProductAttribute({
    required this.key,
    required this.name,
    required this.type,
    required this.isMandatory,
    this.isFilterable = false,
    this.isOld = false,
    this.showInTable = false,
    this.showInMobile = false,
    this.showInInvoice = false,
    this.isVariationAttribute = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'type': type.toString().split('.').last,
      'name': name,
      'isMandatory': isMandatory,
      'isFilterable': isFilterable,
      'showInTable': showInTable,
      'showInMobile': showInMobile,
      'showInInvoice': showInInvoice,
      'isVariationAttribute': isVariationAttribute,
    };
  }

  factory ProductAttribute.fromJson(Map<String, dynamic> json) {
    return ProductAttribute(
      key: json['key'],
      name: json['name'],
      type: FieldType.values
          .firstWhere((e) => e.toString() == 'FieldType.${json['type']}'),
      isMandatory: json['isMandatory'],
      isFilterable: json['isFilterable'],
      isOld: true,
      showInTable: json['showInTable'] ?? false,
      showInMobile: json['showInMobile'] ?? false,
      showInInvoice: json['showInInvoice'] ?? false,
      isVariationAttribute: json['isVariationAttribute'] ?? false,
    );
  }

  @override
  String toString() {
    return toJson().toString();
  }
}
