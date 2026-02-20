import 'package:mahaly/widgets/checks/base_check_screen.dart';

class ReceivableChecksScreen extends BaseChecksScreen {
  const ReceivableChecksScreen({super.key});

  @override
  String get apiEndpoint => '/api/v1/checks/receivable';

  @override
  String get screenTitle => 'الشيكات الواردة ';
}
