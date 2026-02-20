enum StoreStatus {
  active('active'),
  pending('pending'),
  suspended('suspended'),
  overdue('overdue');

  const StoreStatus(this.value);

  final String value;

  /// Get StoreStatus from string value
  static StoreStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return StoreStatus.active;
      case 'pending':
        return StoreStatus.pending;
      case 'suspended':
        return StoreStatus.suspended;
      case 'overdue':
        return StoreStatus.overdue;
      default:
        return StoreStatus.pending; // Default fallback
    }
  }

  /// Check if store is active and operational
  bool get isActive => this == StoreStatus.active;

  /// Check if store is pending review
  bool get isPending => this == StoreStatus.pending;

  /// Check if store is suspended
  bool get isSuspended => this == StoreStatus.suspended;

  /// Check if store is overdue on payments
  bool get isOverdue => this == StoreStatus.overdue;

  /// Check if store can perform operations (active only)
  bool get canOperate => this == StoreStatus.active;

  /// Check if store is in a problematic state
  bool get hasIssues =>
      this == StoreStatus.suspended || this == StoreStatus.overdue;
}
