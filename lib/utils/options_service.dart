import 'package:mahaly/models/product/product_model.dart';

class OptionsService {
  static final OptionsService _instance = OptionsService._internal();

  factory OptionsService() => _instance;

  OptionsService._internal();

  final Map<String, Set<String>> _attributeOptions = {};

  Future<void> updateOptionsFromProducts(List<ProductModel> products) async {
    for (var product in products) {
      for (var entry in product.attributes.entries) {
        final attrName = entry.key;
        final value = entry.value.toString();

        if (_attributeOptions[attrName] == null) {
          _attributeOptions[attrName] = <String>{};
        }
        _attributeOptions[attrName]!.add(value);
      }
    }
  }

  List<String> getOptionsForAttribute(String attributeName,
      {bool includeEmpty = false}) {
    return (_attributeOptions[attributeName]?.toList() ?? []) +
        (includeEmpty ? ['-'] : []);
  }

  void addOptionForAttribute(String attributeName, String newOption) {
    _attributeOptions.putIfAbsent(attributeName, () => <String>{});
    _attributeOptions[attributeName]!.add(newOption);
  }
}
