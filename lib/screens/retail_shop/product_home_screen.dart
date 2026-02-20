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

    return CommonHomeScreen(
      storeName: UserManager.store?.storeName ?? '',
      userEmail: UserManager.user?.mobileNumber ?? '',
      productList: isMobile ? const MobileProductList() : DesktopProductTable(),
      buildFilters: buildFilters,
      isMobile: isMobile,
    );
  }
}

Widget buildFilters(BuildContext context) {
  final filterableAttributes = UserManager.store?.filterableAttributes ?? [];
  final isMobile = isMobileDevice(context);

  return Consumer<ProductProvider>(
    builder: (context, productProvider, child) {
      if (isMobile) {
        return Wrap(
          spacing: Sizes.horizontal_16,
          runSpacing: Sizes.vertical_15,
          children: _buildFilterWidgets(
              context, productProvider, filterableAttributes, isMobile),
        );
      } else {
        return Wrap(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterGroups(
                    context, productProvider, filterableAttributes),
              ],
            ),
          ],
        );
      }
    },
  );
}

Widget _buildFilterGroups(
  BuildContext context,
  ProductProvider productProvider,
  List<ProductAttribute> filterableAttributes,
) {
  final basicFilters = <Widget>[
    Card(
      elevation: Sizes.elevation_1,
      color: Theme.of(context).primaryColor.withAlpha(25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        side: BorderSide(color: Theme.of(context).primaryColor.withAlpha(20)),
      ),
      child: SwitchListTile(
        title: const Text('إظهار المنتجات التي نفذت كميتها'),
        value: productProvider.showZeroQuantity,
        onChanged: (newValue) {
          productProvider.showZeroQuantity = newValue;
          productProvider.filterProducts();
        },
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
        activeColor: Theme.of(context).primaryColor,
      ),
    ),

    Card(
      elevation: Sizes.elevation_1,
      color: Theme.of(context).primaryColor.withAlpha(25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        side: BorderSide(color: Theme.of(context).primaryColor.withAlpha(20)),
      ),
      child: SwitchListTile(
        title: const Text('إظهار المنتجات التي تحتاج سعر التكلفة  '),
        value: productProvider.showZeroCost,
        onChanged: (newValue) {
          productProvider.showZeroCost = newValue;
          productProvider.filterProducts();
        },
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
        activeColor: Theme.of(context).primaryColor,
      ),
    ),
  ];

  final dropdownFilters = <Widget>[];
  final textFilters = <Widget>[];
  final booleanFilters = <Widget>[];
  final dateFilters = <Widget>[];

  for (var attribute in filterableAttributes) {
    final widget =
        _buildFilterWidget(context, productProvider, attribute, false);
    if (widget != null) {
      switch (attribute.type) {
        case FieldType.dropdown:
          dropdownFilters.add(widget);
          break;
        case FieldType.text:
        case FieldType.double:
        case FieldType.integer:
          textFilters.add(widget);
          break;
        case FieldType.boolean:
          booleanFilters.add(widget);
          break;
        case FieldType.date:
          dateFilters.add(widget);
          break;
      }
    }
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: Sizes.horizontal_16,
        runSpacing: Sizes.vertical_15,
        children: basicFilters,
      ),
      if (dropdownFilters.isNotEmpty) ...[
        SizedBox(height: Sizes.height_20),
        const Text('تصنيفات', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: Sizes.height_10),
        Wrap(
            spacing: Sizes.horizontal_16,
            runSpacing: Sizes.vertical_15,
            children: dropdownFilters),
      ],
      if (textFilters.isNotEmpty) ...[
        SizedBox(height: Sizes.height_20),
        const Text('خصائص نصية', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: Sizes.height_10),
        Wrap(
            spacing: Sizes.horizontal_16,
            runSpacing: Sizes.vertical_15,
            children: textFilters),
      ],
      if (booleanFilters.isNotEmpty) ...[
        SizedBox(height: Sizes.height_20),
        const Text('خيارات', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: Sizes.height_10),
        Wrap(
            spacing: Sizes.horizontal_16,
            runSpacing: Sizes.vertical_15,
            children: booleanFilters),
      ],
      if (dateFilters.isNotEmpty) ...[
        SizedBox(height: Sizes.height_20),
        const Text('تواريخ', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: Sizes.height_10),
        Wrap(
            spacing: Sizes.horizontal_16,
            runSpacing: Sizes.vertical_15,
            children: dateFilters),
      ],
    ],
  );
}

List<Widget> _buildFilterWidgets(
    BuildContext context,
    ProductProvider productProvider,
    List<ProductAttribute> filterableAttributes,
    bool isMobile) {
  final widgets = <Widget>[];

  widgets.add(
    SizedBox(
      width: isMobile ? double.infinity : Sizes.width_200,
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
          contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
        ),
      ),
    ),
  );

  widgets.add(
    SizedBox(
      width: isMobile ? double.infinity : Sizes.width_200,
      child: Card(
        elevation: Sizes.elevation_1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        child: SwitchListTile(
          title: const Text('إظهار المنتجات التي تحتاج سعر التكلفة'),
          value: productProvider.showZeroCost,
          onChanged: (newValue) {
            productProvider.showZeroCost = newValue;
            productProvider.filterProducts();
          },
          contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
        ),
      ),
    ),
  );

  for (var attribute in filterableAttributes) {
    final widget =
        _buildFilterWidget(context, productProvider, attribute, isMobile);
    if (widget != null) {
      widgets.add(widget);
    }
  }

  return widgets;
}

Widget? _buildFilterWidget(
    BuildContext context,
    ProductProvider productProvider,
    ProductAttribute attribute,
    bool isMobile) {
  final fieldWidth = isMobile ? double.infinity : Sizes.width_255;

  switch (attribute.type) {
    case FieldType.text:
    case FieldType.double:
    case FieldType.integer:
      return SizedBox(
        width: fieldWidth,
        child: CustomizedInputField(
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
        ),
      );

    case FieldType.dropdown:
      final options = OptionsService().getOptionsForAttribute(
        attribute.key,
        includeEmpty: true,
      );
      if (options.isEmpty) {
        return null;
      }
      return SizedBox(
        // width: fieldWidth,
        child: DropdownButtonFormField<String>(
          value: productProvider.selectedFilters[attribute.key],
          decoration: InputDecoration(
            labelText: attribute.name,
            prefixIcon: const Icon(Icons.filter_list),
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
              productProvider.selectedFilters[attribute.key] = newValue;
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

    case FieldType.boolean:
      return SizedBox(
        width: fieldWidth,
        child: Card(
          elevation: Sizes.elevation_1,
          color: productProvider.selectedFilters[attribute.key] == true
              ? Theme.of(context).primaryColor.withOpacity(0.05)
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            side: BorderSide(
              color: productProvider.selectedFilters[attribute.key] == true
                  ? Theme.of(context).primaryColor.withOpacity(0.2)
                  : Colors.grey.shade300,
            ),
          ),
          child: SwitchListTile(
            title: Text(attribute.name),
            value: productProvider.selectedFilters[attribute.key] ?? false,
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
            activeColor: Theme.of(context).primaryColor,
          ),
        ),
      );

    case FieldType.date:
      return SizedBox(
        width: fieldWidth,
        child: CustomizedInputField(
          initialValue: productProvider.selectedFilters[attribute.key] != null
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
        ),
      );
  }
}
