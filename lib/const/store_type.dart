enum StoreType {
  tiresAndRepairs,
  retailShop,
  carWash,
  restaurant,
}

extension StoreTypeExtension on StoreType {
  String get displayName {
    switch (this) {
      case StoreType.tiresAndRepairs:
        return 'اطارات و بناشر';
      case StoreType.retailShop:
        return 'محل مفرق';
      case StoreType.carWash:
        return 'غسيل سيارات';
      case StoreType.restaurant:
        return 'مطعم';
      default:
        return '';
    }
  }

  String get id {
    switch (this) {
      case StoreType.tiresAndRepairs:
        return 'tires';
      case StoreType.retailShop:
        return 'retail';
      case StoreType.carWash:
        return 'carWash';
      case StoreType.restaurant:
        return 'restaurant';
      default:
        return '';
    }
  }

  static StoreType fromId(String id) {
    switch (id) {
      case 'tires':
        return StoreType.tiresAndRepairs;
      case 'retail':
        return StoreType.retailShop;
      case 'carWash':
        return StoreType.carWash;
      case 'restaurant':
        return StoreType.restaurant;
      default:
        return StoreType.retailShop;
    }
  }

  String toJson() {
    switch (this) {
      case StoreType.tiresAndRepairs:
        return 'tires';
      case StoreType.retailShop:
        return 'retail';
      case StoreType.carWash:
        return 'carWash';
      case StoreType.restaurant:
        return 'restaurant';
      default:
        return '';
    }
  }
}
