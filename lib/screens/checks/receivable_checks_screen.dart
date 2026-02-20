import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/screens/checks/base_check_screen.dart';
import 'package:mahaly/services/checks_service.dart';

class ReceivableChecksScreen extends BaseChecksScreen {
  const ReceivableChecksScreen({super.key});

  @override
  ChecksService get checksService => ChecksService.receivable();

  @override
  String get screenTitle => 'receivableChecksTitle'.tr();
}
