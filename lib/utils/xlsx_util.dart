import 'dart:io';

import 'package:excel/excel.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stocktaking/models/customer_model.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';

class XlsxUtil {
  Future<void> exportProductsToExcel(products) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];

    List<CellValue> headers = [
      const TextCellValue("_id"),
      const TextCellValue("name"),
      // const TextCellValue("Description"),
      const TextCellValue("quantity"),
      // const TextCellValue("Quantity Per Box"),
      const TextCellValue("salePrice"),
      // const TextCellValue("Retail Price"),
      const TextCellValue("costPrice"),
      const TextCellValue("addedBy"),
      const TextCellValue("editedBy"),
      const TextCellValue("addedOn"),
      const TextCellValue("editedOn"),
      // const TextCellValue("Location"),
      const TextCellValue("status"),
      const TextCellValue("brandName"),
    ];
    sheetObject.appendRow(headers);

    // Add the data
    for (var product in products) {
      if (product is! TiresAndRepairsProductModel) continue;
      List<dynamic> row = [
        product.id,
        product.name,
        // product.description,
        product.quantity,
        // product.quantityPerBox,
        product.salePrice,
        // product.retailPrice,
        product.costPrice,
        product.addedBy,
        product.editedBy,
        product.addedOn.toIso8601String(),
        product.editedOn.toIso8601String(),
        // product.location.name,
        product.status.name,
        product.brandName,
      ];
      //to cellValue
      List<CellValue> cellValues =
          row.map((e) => TextCellValue(e.toString())).toList();

      sheetObject.appendRow(cellValues);
    }

    // Save the file
    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/products_${DateTime.now().toIso8601String()}.xlsx";
    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    print("Exported to $outputFile");
    Get.snackbar("Success", "Exported to $outputFile");
  }

  void exportSalesOrdersToExcel(List<OrderModel> filteredOrders) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
    List<CellValue> headers = [
      const TextCellValue("_id"),
      const TextCellValue("totalPrice"),
      const TextCellValue("totalDiscount"),
      const TextCellValue("date"),
      const TextCellValue("customerName"),
      const TextCellValue("customerId"),
      const TextCellValue("paidAmount"),
    ];

    sheetObject.appendRow(headers);

    for (var order in filteredOrders) {
      List<dynamic> row = [
        order.id,
        order.totalPrice,
        order.totalDiscount ?? 0,
        order.date.toIso8601String(),
        order.customerName,
        order.customerId ?? 0,
        order.paidAmount ?? 0,
      ];
      List<CellValue> cellValues =
          row.map((e) => TextCellValue(e.toString())).toList();
      sheetObject.appendRow(cellValues);
    }

    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/sales_${DateTime.now().toIso8601String()}.xlsx";

    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    print("Exported to $outputFile");
    Get.snackbar("Success", "Exported to $outputFile");
  }

  void exportSalesOrdersProductsToExcel(List<OrderModel> filteredOrders) async{
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
    List<CellValue> headers = [
      const TextCellValue("orderId"),
      const TextCellValue("productId"),
      const TextCellValue("productName"),
      const TextCellValue("quantity"),
      const TextCellValue("price"),
      const TextCellValue("costPrice"),
    ];

    sheetObject.appendRow(headers);

    for (var order in filteredOrders) {
      for (var product in order.products) {
        List<dynamic> row = [
          order.id,
          product.productId,
          product.name,
          product.quantity,
          product.price,
          product.costPrice,
        ];
        List<CellValue> cellValues =
            row.map((e) => TextCellValue(e.toString())).toList();
        sheetObject.appendRow(cellValues);
      }
    }

    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/sales_products_${DateTime.now().toIso8601String()}.xlsx";

    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    print("Exported to $outputFile");
    Get.snackbar("Success", "Exported to $outputFile");
  }

  void exportSalesOrdersTransactionToExcel(
      List<OrderModel> filteredOrders) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
    List<CellValue> headers = [
      const TextCellValue("orderId"),
      const TextCellValue("paidAmount"),
      const TextCellValue("date"),
    ];

    sheetObject.appendRow(headers);

    for (var order in filteredOrders) {
      for (var transaction in order.transactions) {
        List<dynamic> row = [
          order.id,
          transaction.paidAmount,
          transaction.date.toDate().toIso8601String(),
        ];
        List<CellValue> cellValues =
            row.map((e) => TextCellValue(e.toString())).toList();
        sheetObject.appendRow(cellValues);
      }
    }

    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/sales_transactions_${DateTime.now().toIso8601String()}.xlsx";

    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    print("Exported to $outputFile");
    Get.snackbar("Success", "Exported to $outputFile");
  }

  void exportCustomerToExcel(List<CustomerModel> customers) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];

    List<CellValue> headers = [
      const TextCellValue("_id"),
      const TextCellValue("name"),
      const TextCellValue("phoneNumber"),
      const TextCellValue("createdOn"),
    ];

    sheetObject.appendRow(headers);

    for (var customer in customers) {
      List<dynamic> row = [
        customer.id,
        customer.name,
        customer.phoneNumber,
        customer.createdOn,
      ];
      List<CellValue> cellValues =
          row.map((e) => TextCellValue(e.toString())).toList();
      sheetObject.appendRow(cellValues);
    }

    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/customers_${DateTime.now().toIso8601String()}.xlsx";

    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    print("Exported to $outputFile");
    Get.snackbar("Success", "Exported to $outputFile");
  }
}
