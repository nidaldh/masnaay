import 'package:flutter/material.dart';

enum ProductStatus {
  edited,
  redo,
  completed;

  String get name {
    switch (this) {
      case ProductStatus.edited:
        return 'معدل';
      case ProductStatus.redo:
        return 'اعادة';
      case ProductStatus.completed:
        return 'معتمد';
      default:
        return 'معدل';
    }
  }

  Color get color {
    switch (this) {
      case ProductStatus.edited:
        return Colors.orange;
      case ProductStatus.redo:
        return Colors.red;
      case ProductStatus.completed:
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  static ProductStatus fromName(String name) {
    switch (name) {
      case 'معدل':
        return ProductStatus.edited;
      case 'اعادة':
        return ProductStatus.redo;
      case 'معتمد':
        return ProductStatus.completed;
      default:
        return ProductStatus.edited;
    }
  }
}

enum ProductLocation {
  aboveDam,
  smallStore,
  largeStore,
  einyabroudStore;

  String get name {
    switch (this) {
      case ProductLocation.aboveDam:
        return 'فوق السدة';
      case ProductLocation.smallStore:
        return 'المحل الصغير';
      case ProductLocation.einyabroudStore:
        return 'مخزن البلد';
      default:
        return 'المحل الكبير';
    }
  }

  static ProductLocation fromName(String name) {
    switch (name) {
      case 'فوق السدة':
        return ProductLocation.aboveDam;
      case 'المحل الصغير':
        return ProductLocation.smallStore;
      case 'مخزن البلد':
        return ProductLocation.einyabroudStore;
      default:
        return ProductLocation.largeStore;
    }
  }
}

enum CheckStatus {
  pending(code: 'pending'),
  cleared(code: 'cleared'),
  bounced(code: 'bounced'),
  cancelled(code: 'cancelled');

  final String code;

  const CheckStatus({required this.code});

  String get name {
    switch (this) {
      case CheckStatus.pending:
        return 'معلق';
      case CheckStatus.cleared:
        return 'مسدد';
      case CheckStatus.bounced:
        return 'مرتد';
      case CheckStatus.cancelled:
        return 'ملغي';
      default:
        return 'معلق';
    }
  }

  static CheckStatus fromName(String name) {
    switch (name) {
      case 'معلق':
        return CheckStatus.pending;
      case 'مسدد':
        return CheckStatus.cleared;
      case 'مرتد':
        return CheckStatus.bounced;
      case 'ملغي':
        return CheckStatus.cancelled;
      default:
        return CheckStatus.pending;
    }
  }

  static CheckStatus fromCode(String code) {
    switch (code) {
      case 'pending':
        return CheckStatus.pending;
      case 'cleared':
        return CheckStatus.cleared;
      case 'bounced':
        return CheckStatus.bounced;
      case 'cancelled':
        return CheckStatus.cancelled;
      default:
        return CheckStatus.pending;
    }
  }
}
