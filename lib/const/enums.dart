import 'package:easy_localization/easy_localization.dart';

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
        return 'statusPending'.tr();
      case CheckStatus.cleared:
        return 'statusCleared'.tr();
      case CheckStatus.bounced:
        return 'statusBounced'.tr();
      case CheckStatus.cancelled:
        return 'statusCancelled'.tr();
    }
  }

  static CheckStatus fromName(String name) {
    switch (name) {
      case 'pending':
        return CheckStatus.pending;
      case 'paid':
        return CheckStatus.cleared;
      case 'bounced':
        return CheckStatus.bounced;
      case 'cancelled':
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
