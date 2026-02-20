enum StoreType {
  tiresAndRepairs,
  retailShop,
}

extension StoreTypeExtension on StoreType {
  String get displayName {
    switch (this) {
      case StoreType.tiresAndRepairs:
        return 'اطارات و بناشر';
      case StoreType.retailShop:
        return 'محل مفرق';
      default:
        return '';
    }
  }

  String get id {
    switch (this) {
      case StoreType.tiresAndRepairs:
        return '1';
      case StoreType.retailShop:
        return '2';
      default:
        return '';
    }
  }

  static StoreType fromId(String id) {
    switch (id) {
      case '1':
        return StoreType.tiresAndRepairs;
      case '2':
        return StoreType.retailShop;
      default:
        return StoreType.retailShop;
    }
  }
}
