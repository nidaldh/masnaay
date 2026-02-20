// lib/screens/retail_shop/product_home_screen.dart
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/common_home_screen.dart';
import 'package:mahaly/screens/retail_shop/mobile_product_list.dart';
import 'package:mahaly/screens/retail_shop/desktop_product_table.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';

class ProductHomeScreen extends StatefulWidget {
  const ProductHomeScreen({super.key});

  @override
  State<ProductHomeScreen> createState() => _ProductHomeScreenState();
}

class _ProductHomeScreenState extends State<ProductHomeScreen> {
  @override
  void initState() {
    super.initState();
    initAttributes();
  }

  void initAttributes() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = isMobileDevice(context);
    final fontSize = isMobile ? Sizes.textSize_12 : Sizes.textSize_18;
    final screenWidth = MediaQuery.of(context).size.width;

    return CommonHomeScreen(
      storeName: UserManager.store?.storeName ?? '',
      userEmail: UserManager.user?.mobileNumber ?? '',
      productList: isMobile
          ? const MobileProductList()
          : DesktopProductTable(
        fontSize: fontSize,
        screenWidth: screenWidth,
      ),
      buildFilters: buildFilters,
      isMobile: isMobile,
    );
  }
}

Widget buildFilters(BuildContext context) {
  final filterableAttributes = UserManager.store?.filterableAttributes ?? [];
  return Consumer<ProductProvider>(builder: (context, productProvider, child) {
    return Wrap(
      spacing: Sizes.horizontal_16,
      runSpacing: Sizes.vertical_15,
      children: [
        SizedBox(
          width: isMobileDevice(context) ? double.infinity : Sizes.width_200,
          child: Card(
            elevation: Sizes.elevation_1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            child: SwitchListTile(
              title: const Text('إظهار المنتجات التي نفذت كميتها'),
              value: productProvider.showZeroQuantity,
              onChanged: (newValue) {
                productProvider.showZeroQuantity = newValue;
                productProvider.filterProducts();
              },
              contentPadding:
              EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
            ),
          ),
        ),
        ...filterableAttributes.map((attribute) {
          Widget filterWidget;

          final fieldWidth =
          isMobileDevice(context) ? double.infinity : Sizes.width_200;

          switch (attribute.type) {
            case FieldType.text:
            case FieldType.double:
            case FieldType.integer:
              filterWidget = CustomizedInputField(
                initialValue: productProvider.selectedFilters[attribute.key],
                labelText: attribute.name,
                onChanged: (value) {
                  if (value.isEmpty) {
                    productProvider.selectedFilters.remove(attribute.key);
                  } else {
                    productProvider.selectedFilters[attribute.key] = value;
                  }
                  productProvider.filterProducts();
                },
              );
              break;
            case FieldType.dropdown:
              final options = OptionsService().getOptionsForAttribute(
                attribute.key,
                includeEmpty: true,
              );
              if (options.isEmpty) {
                return const SizedBox.shrink();
              }
              filterWidget = SizedBox(
                width: fieldWidth,
                child: DropdownButtonFormField<String>(
                  value: productProvider.selectedFilters[attribute.key],
                  decoration: InputDecoration(
                    labelText: attribute.name,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_16,
                      vertical: Sizes.vertical_15,
                    ),
                  ),
                  onChanged: (newValue) {
                    if (newValue == null) {
                      productProvider.selectedFilters.remove(attribute.key);
                    } else {
                      productProvider.selectedFilters[attribute.key] =
                          newValue;
                    }
                    productProvider.filterProducts();
                  },
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('الكل'),
                    ),
                    ...options.map(
                          (option) => DropdownMenuItem<String>(
                        value: option,
                        child: Text(option),
                      ),
                    ),
                  ],
                ),
              );
              break;
            case FieldType.boolean:
              filterWidget = SizedBox(
                width: fieldWidth,
                child: Card(
                  elevation: Sizes.elevation_1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  child: SwitchListTile(
                    title: Text(attribute.name),
                    value: productProvider.selectedFilters[attribute.key] ??
                        false,
                    onChanged: (newValue) {
                      if (newValue) {
                        productProvider.selectedFilters[attribute.key] = true;
                      } else {
                        productProvider.selectedFilters.remove(attribute.key);
                      }
                      productProvider.filterProducts();
                    },
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
                  ),
                ),
              );
              break;
            case FieldType.date:
              filterWidget = CustomizedInputField(
                initialValue: productProvider.selectedFilters[attribute.key] !=
                    null
                    ? dateFormatter
                    .format(productProvider.selectedFilters[attribute.key])
                    : null,
                labelText: attribute.name,
                readOnly: true,
                onTap: () async {
                  final date = await showAppDatePicker(context);
                  if (date != null) {
                    productProvider.selectedFilters[attribute.key] = date;
                    productProvider.filterProducts();
                  }
                },
              );
              break;
          }
          return filterWidget;
        }).toList(),
      ],
    );
  });
}