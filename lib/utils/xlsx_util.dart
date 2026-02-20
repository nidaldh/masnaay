import 'dart:io';

import 'package:excel/excel.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

class XlsxUtil {
  Future<void> exportProductsToExcel(products) async {
    var excel = Excel.createExcel(); // Create a new Excel document
    Sheet sheetObject = excel['Sheet1'];

    List<CellValue> headers = [
      const TextCellValue("ID"),
      const TextCellValue("Name"),
      const TextCellValue("Description"),
      const TextCellValue("Quantity"),
      const TextCellValue("Quantity Per Box"),
      const TextCellValue("Sale Price"),
      const TextCellValue("Retail Price"),
      const TextCellValue("Industrial Price"),
      const TextCellValue("Added By"),
      const TextCellValue("Edited By"),
      const TextCellValue("Added On"),
      const TextCellValue("Edited On"),
      const TextCellValue("Location"),
      const TextCellValue("Status")
    ];
    sheetObject.appendRow(headers);

    // Add the data
    for (var product in products) {
      List<dynamic> row = [
        product.id,
        product.name,
        product.description,
        product.quantity,
        product.quantityPerBox,
        product.salePrice,
        product.retailPrice,
        product.costPrice,
        product.addedBy,
        product.editedBy,
        product.addedOn.toIso8601String(),
        product.editedOn.toIso8601String(),
        product.location.name,
        product.status.name
      ];
      //to cellValue
      List<CellValue> cellValues =
          row.map((e) => TextCellValue(e.toString())).toList();

      sheetObject.appendRow(cellValues);
    }

    // Save the file
    Directory? directory = await getApplicationDocumentsDirectory();

    if (directory != null) {
      String outputFile =
          "${directory.path}/products_${DateTime.now().toIso8601String()}.xlsx";
      File(outputFile)
        ..createSync(recursive: true)
        ..writeAsBytesSync(excel.encode()!);
      Get.snackbar("Success", "Exported to $outputFile");
    } else {
      Get.snackbar("Error", "Could not access storage");
    }
  }
}
