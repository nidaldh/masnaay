// import 'package:flutter/cupertino.dart';
// import 'package:mahaly/const/router.dart';
// import 'package:mahaly/models/contact_model.dart';
// import 'package:mahaly/screens/abstract/base_payment_screen.dart';
// import 'package:mahaly/utils/snack_bar.dart';
//
// class VendorPaymentScreen extends StatelessWidget {
//   final ContactModel vendor;
//
//   const VendorPaymentScreen({
//     super.key,
//     required this.vendor,
//   });
//
//   void onSubmit(VendorPaymentProvider paymentProvider) async {
//     if (paymentProvider.selectedPaymentMethods.isEmpty) {
//       errorSnackBar('الرجاء اختيار طريقة دفع واحدة على الأقل');
//       return;
//     }
//
//     bool success = await paymentProvider.addPayment();
//     if (success) {
//       router.pop(true);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = VendorPaymentProvider(
//       vendor: vendor,
//       unpaidAmount: vendor.balance,
//     )..fetchAvailableChecks();
//     return BasePaymentScreen(
//       paymentProvider: provider,
//       title: 'إضافة معلومات الدفع',
//       onSubmit: () => onSubmit(provider),
//     );
//   }
// }
