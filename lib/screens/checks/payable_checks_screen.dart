import 'package:mahaly/widgets/checks/base_check_screen.dart';

class PayableChecksScreen extends BaseChecksScreen {
  const PayableChecksScreen({super.key});

  @override
  String get apiEndpoint => '/api/v1/checks/payable';

  @override
  String get screenTitle => 'الشيكات الصادرة';
}
