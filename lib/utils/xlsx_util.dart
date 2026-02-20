import 'dart:io';

import 'package:excel/excel.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stocktaking/models/customer_model.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/models/retail_shop_product_model.dart';

class XlsxUtil {
  Future<void> exportProductsToExcel(products) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
//_id	name	quantity	salePrice	costPrice	addedBy	editedBy	addedOn	editedOn	status	brandName
//    required super.id,
//     required super.name,
//     required super.quantity,
//     required super.salePrice,
//     required super.costPrice,
//     required super.addedBy,
//     required super.editedBy,
//     required super.addedOn,
//     required super.editedOn,
//     required super.location,
//     required this.minPrice,
//     required this.description,
//     required this.quantityPerBox,
    List<CellValue> headers = [
      TextCellValue("_id"),
      TextCellValue("name"),
      TextCellValue("quantity"),
      TextCellValue("salePrice"),
      TextCellValue("costPrice"),
      TextCellValue("addedBy"),
      TextCellValue("editedBy"),
      TextCellValue("addedOn"),
      TextCellValue("editedOn"),
      TextCellValue("location"),
      TextCellValue("minPrice"),
      TextCellValue("description"),
      TextCellValue("quantityPerBox"),
    ];
    sheetObject.appendRow(headers);

    // Add the data
    for (RetailShopProductModel product in products) {
      List<dynamic> row = [
        product.id,
        product.name,
        product.quantity,
        product.salePrice,
        product.costPrice,
        product.addedBy,
        product.editedBy,
        product.addedOn,
        product.editedOn,
        product.location,
        product.minPrice,
        product.description,
        product.quantityPerBox,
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
    Get.snackbar("Success", "Exported to $outputFile");
    print("Exported to $outputFile");
  }

  Future<void> exportCustomerToExcel(List<CustomerModel> customers) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
    //_id	name
    // phoneNumber
    // createdOn

    List<CellValue> headers = [
      TextCellValue("_id"),
      TextCellValue("name"),
      TextCellValue("phoneNumber"),
      TextCellValue("createdOn"),
    ];

    sheetObject.appendRow(headers);

    // Add the data
    for (var customer in customers) {
      List<dynamic> row = [
        customer.id,
        customer.name,
        customer.phoneNumber,
        customer.createdOn,
      ];
      //to cellValue
      List<CellValue> cellValues =
          row.map((e) => TextCellValue(e.toString())).toList();

      sheetObject.appendRow(cellValues);
    }

    // Save the file
    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/customers_${DateTime.now().toIso8601String()}.xlsx";
    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    Get.snackbar("Success", "Exported to $outputFile");
    print("Exported to $outputFile");
  }

  Future<void> exportOrdersToExcel(List<OrderModel> orders) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
//_id
// totalPrice
// totalDiscount
// date
// customerName
// customerId
// paidAmount

    List<CellValue> headers = [
      TextCellValue("_id"),
      TextCellValue("totalPrice"),
      TextCellValue("totalDiscount"),
      TextCellValue("date"),
      TextCellValue("customerName"),
      TextCellValue("customerId"),
      TextCellValue("paidAmount"),
    ];

    sheetObject.appendRow(headers);

    // Add the data
    for (var order in orders) {
      List<dynamic> row = [
        order.id,
        order.totalPrice,
        order.totalDiscount,
        order.date,
        order.customerName,
        order.customerId,
        order.paidAmount,
      ];
      //to cellValue
      List<CellValue> cellValues =
          row.map((e) => TextCellValue(e.toString())).toList();

      sheetObject.appendRow(cellValues);
    }

    // Save the file
    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/orders_${DateTime.now().toIso8601String()}.xlsx";
    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    Get.snackbar("Success", "Exported to $outputFile");
    print("Exported to $outputFile");
  }

  Future<void> exportsales_transactionsToExcel(List<OrderModel> orders) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
//orderId
// paidAmount
// date

    List<CellValue> headers = [
      TextCellValue("orderId"),
      TextCellValue("paidAmount"),
      TextCellValue("date"),
    ];

    sheetObject.appendRow(headers);

    // Add the data
    for (var order in orders) {
      for (var transaction in order.transactions) {
        List<dynamic> row = [
          order.id,
          transaction.paidAmount,
          transaction.date.toDate(),
        ];
        //to cellValue
        List<CellValue> cellValues =
            row.map((e) => TextCellValue(e.toString())).toList();

        sheetObject.appendRow(cellValues);
      }
    }

    // Save the file
    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/sales_transactions_${DateTime.now().toIso8601String()}.xlsx";
    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    Get.snackbar("Success", "Exported to $outputFile");
    print("Exported to $outputFile");
  }

  //sales_products
  Future<void> exportsales_productsToExcel(List<OrderModel> orders) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];
    //orderId	productId
    // productName
    // quantity	price	costPrice

    List<CellValue> headers = [
      TextCellValue("orderId"),
      TextCellValue("productId"),
      TextCellValue("productName"),
      TextCellValue("quantity"),
      TextCellValue("price"),
      TextCellValue("costPrice"),
      TextCellValue("location"),
    ];

    sheetObject.appendRow(headers);

    // Add the data
    for (var order in orders) {
      for (var product in order.products) {
        List<dynamic> row = [
          order.id,
          product.productId,
          product.name,
          product.quantity,
          product.price,
          product.costPrice,
          product.location,
        ];
        //to cellValue
        List<CellValue> cellValues =
            row.map((e) => TextCellValue(e.toString())).toList();

        sheetObject.appendRow(cellValues);
      }
    }

    // Save the file
    Directory? directory = await getApplicationDocumentsDirectory();

    String outputFile =
        "${directory.path}/sales_products_${DateTime.now().toIso8601String()}.xlsx";
    File(outputFile)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    Get.snackbar("Success", "Exported to $outputFile");
    print("Exported to $outputFile");
  }
}
