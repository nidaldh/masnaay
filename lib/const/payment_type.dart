enum PaymentType {
  cash('cash'),
  checkReceivable('check_receivable'),
  checkPayable('check_payable'),
  checkReceivableUsed('check_receivable_used');

  final String code;

  const PaymentType(this.code);

  static PaymentType fromCode(String code) {
    switch (code) {
      case 'check_receivable':
        return checkReceivable;
      case 'check_payable':
        return checkPayable;
      case 'check_receivable_used':
        return checkReceivableUsed;
      default:
        return cash;
    }
  }

  static String displayText(PaymentType type) {
    switch (type) {
      case cash:
        return 'نقدي';
      case checkReceivable:
        return 'شيك مستحق';
      case checkPayable:
        return 'شيك مدفوع';
      case checkReceivableUsed:
        return 'شيك مستحق مستخدم';
    }
  }

  //is check
  bool get isCheck {
    return this == checkReceivable ||
        this == checkPayable ||
        this == checkReceivableUsed;
  }
}
