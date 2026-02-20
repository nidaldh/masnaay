import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/screens/checks/base_check_screen.dart';
import 'package:mahaly/services/checks_service.dart';

class PayableChecksScreen extends BaseChecksScreen {
  const PayableChecksScreen({super.key});

  @override
  ChecksService get checksService => ChecksService.payable();

  @override
  String get screenTitle => 'payableChecksTitle'.tr();
}
