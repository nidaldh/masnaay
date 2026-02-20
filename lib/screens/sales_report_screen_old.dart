// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:stocktaking/controllers/sales_report_controller.dart';
//
// class SalesReportScreen extends StatefulWidget {
//   const SalesReportScreen({super.key});
//
//   @override
//   _SalesReportScreenState createState() => _SalesReportScreenState();
// }
//
// class _SalesReportScreenState extends State<SalesReportScreen> {
//   final salesReportController = Get.put(SalesReportController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('تقرير المبيعات'),
//         backgroundColor: Colors.grey,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             GetBuilder<SalesReportController>(builder: (salesReportController) {
//               final totalSales = salesReportController.orders.fold<double>(
//                 0.0,
//                 (sum, order) => sum + order['totalPrice'],
//               );
//               return Container(
//                 padding: const EdgeInsets.all(16.0),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'المبلغ الإجمالي:',
//                       style:
//                           TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                     ),
//                     Text(
//                       '₪${totalSales.toStringAsFixed(1)}',
//                       style: const TextStyle(
//                           fontSize: 20, fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               );
//             }),
//             const SizedBox(height: 20),
//             Expanded(
//               child: GetBuilder<SalesReportController>(
//                   builder: (salesReportController) {
//                 if (salesReportController.isLoading) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//                 if (salesReportController.errorMessage.isNotEmpty) {
//                   return Center(
//                     child: Text(
//                       salesReportController.errorMessage,
//                       style: const TextStyle(color: Colors.red, fontSize: 16),
//                     ),
//                   );
//                 }
//                 if (salesReportController.orders.isEmpty) {
//                   return const Center(child: Text('لا توجد مبيعات.'));
//                 }
//
//                 return Center(
//                   child: SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Container(
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey, width: 2),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: DataTable(
//                         columns: [
//                           DataColumn(
//                             label: Text(
//                               'التاريخ',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.grey[800],
//                               ),
//                             ),
//                           ),
//                           DataColumn(
//                             label: Text(
//                               'عدد المنتجات',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.grey[800],
//                               ),
//                             ),
//                           ),
//                           DataColumn(
//                             label: Text(
//                               'المبلغ الإجمالي',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.grey[800],
//                               ),
//                             ),
//                           ),
//                         ],
//                         showCheckboxColumn: false,
//                         rows: List<DataRow>.generate(
//                           salesReportController.orders.length,
//                           (index) {
//                             final order = salesReportController.orders[index];
//                             final date = order['date'].toDate();
//                             final formattedDate =
//                                 DateFormat('yyyy-MM-dd – kk:mm').format(date);
//                             final products = List<Map<String, dynamic>>.from(
//                                 order['products']);
//                             final totalPrice = order['totalPrice'];
//                             final productCount = products.length;
//
//                             return DataRow(
//                               color: WidgetStateProperty.resolveWith<Color>(
//                                 (Set<WidgetState> states) {
//                                   return index % 2 == 0
//                                       ? Colors.grey.withOpacity(0.1)
//                                       : Colors.white;
//                                 },
//                               ),
//                               cells: [
//                                 DataCell(
//                                   Text(
//                                     formattedDate,
//                                     style: const TextStyle(fontSize: 16),
//                                   ),
//                                   onTap: () => _showOrderDetails(order),
//                                 ),
//                                 DataCell(
//                                   Text(
//                                     productCount.toString(),
//                                     style: const TextStyle(fontSize: 16),
//                                   ),
//                                   onTap: () => _showOrderDetails(order),
//                                 ),
//                                 DataCell(
//                                   Text(
//                                     '₪${totalPrice.toStringAsFixed(1)}',
//                                     style: const TextStyle(fontSize: 16),
//                                   ),
//                                   onTap: () => _showOrderDetails(order),
//                                 ),
//                               ],
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               }),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showOrderDetails(DocumentSnapshot order) {
//     final date = order['date'].toDate();
//     final formattedDate = DateFormat('yyyy-MM-dd – kk:mm').format(date);
//     final products = List<Map<String, dynamic>>.from(order['products']);
//     final totalPrice = order['totalPrice'];
//
//     showModalBottomSheet(
//       context: context,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'تفاصيل الطلب - $formattedDate',
//                 style:
//                     const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const Divider(),
//               ...products.map((product) => ListTile(
//                     title: Text(product['name']),
//                     subtitle: Text(
//                       '${product['quantity']} × ₪${product['price'].toStringAsFixed(1)}',
//                     ),
//                   )),
//               const Divider(),
//               ListTile(
//                 title: const Text('الإجمالي'),
//                 subtitle: Text('₪${totalPrice.toStringAsFixed(1)}'),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
