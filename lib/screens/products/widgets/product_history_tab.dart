import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/services/product_service.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/models/product/product_attributes.dart';

class ProductHistorySection extends StatefulWidget {
  final dynamic productId;

  const ProductHistorySection({super.key, required this.productId});

  @override
  State<ProductHistorySection> createState() => _ProductHistorySectionState();
}

class _ProductHistorySectionState extends State<ProductHistorySection> {
  bool _isLoading = true;
  List<dynamic> _history = [];
  List<ProductAttribute> _attributeDefinitions = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await Future.wait([
      _fetchHistory(),
      _loadAttributeDefinitions(),
    ]);
  }

  Future<void> _loadAttributeDefinitions() async {
    final attrs = await UserManager.getProductAttributes();
    if (mounted) {
      setState(() {
        _attributeDefinitions = attrs ?? [];
      });
    }
  }

  Future<void> _fetchHistory() async {
    try {
      final result = await ProductService.getHistory(widget.productId);
      if (mounted) {
        setState(() {
          _history = result.data ?? [];
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey[300]),
            SizedBox(height: Sizes.p16),
            Text('noHistory'.tr()),
          ],
        ),
      );
    }

    final displayHistory = _history.take(5).toList();

    return Column(
      children: [
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(horizontal: Sizes.p16),
          itemCount: displayHistory.length,
          itemBuilder: (context, index) {
            final item = displayHistory[index];
            return _HistoryItem(
              item: item,
              attributeDefinitions: _attributeDefinitions,
            );
          },
        ),
        if (_history.length > 5) ...[
          Padding(
            padding: EdgeInsets.all(Sizes.p16),
            child: TextButton.icon(
              onPressed: () {
                context.push(
                  AppPaths.productHistory
                      .replaceFirst(':productId', widget.productId.toString()),
                );
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('عرض كامل السجل'),
            ),
          ),
        ],
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final List<ProductAttribute> attributeDefinitions;

  const _HistoryItem({
    required this.item,
    required this.attributeDefinitions,
  });

  @override
  Widget build(BuildContext context) {
    final type = item['type'] as String?;
    final createdAt = item['created_at'] != null
        ? DateTime.tryParse(item['created_at'])
        : null;
    final description = item['description'] as String? ?? '';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline Line and Dot
          Column(
            children: [
              _buildTimelineDot(type),
              Expanded(
                child: Container(
                  width: 1,
                  color: Colors.grey[300],
                ),
              ),
            ],
          ),
          SizedBox(width: Sizes.p16),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: Sizes.p24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getTypeLabel(type),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                      ),
                      if (createdAt != null)
                        Text(
                          dateFormatter.format(createdAt),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[500],
                                    fontSize: 10,
                                  ),
                        ),
                    ],
                  ),
                  SizedBox(height: Sizes.p4),
                  Text(
                    _cleanDescription(description),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineDot(String? type) {
    Color color;
    switch (type) {
      case 'insert':
        color = Colors.green;
        break;
      case 'update':
        color = Colors.blue;
        break;
      case 'purchase':
        color = Colors.orange;
        break;
      case 'purchase_remove':
      case 'purchase_delete':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  String _getTypeLabel(String? type) {
    switch (type) {
      case 'insert':
        return 'historyTypeInsert'.tr();
      case 'update':
        return 'historyTypeUpdate'.tr();
      case 'purchase':
        return 'historyTypePurchase'.tr();
      case 'purchase_remove':
      case 'purchase_delete':
        return 'historyTypePurchaseRemove'.tr();
      default:
        return 'historyTypeUnknown'.tr();
    }
  }

  String _cleanDescription(String rawDescription) {
    try {
      final startIndex = rawDescription.indexOf('{');
      if (startIndex == -1) return rawDescription;

      final endIndex = rawDescription.lastIndexOf('}');
      if (endIndex == -1) return rawDescription;

      final jsonStr = rawDescription.substring(startIndex, endIndex + 1);
      final data = jsonDecode(jsonStr);

      if (data is Map<String, dynamic>) {
        final List<String> changes = [];
        final dataArabicNames = {
          "name": "الاسم",
          "salePrice": "سعر البيع",
          "quantity": "الكمية",
          "costPrice": "سعر التكلفة",
          "attributes": "الخصائص",
          "location": "الموقع",
          "minPrice": "أقل سعر",
        };

        String getLabel(String key) {
          final definition = attributeDefinitions.firstWhere(
            (attr) => attr.key == key,
            orElse: () => ProductAttribute(
              key: key,
              name: dataArabicNames[key] ?? key,
              type: FieldType.text,
              isMandatory: false,
            ),
          );
          return definition.name;
        }

        data.forEach((key, value) {
          final label = dataArabicNames[key] ?? key;
          if (key == 'attributes' && value is Map<String, dynamic>) {
            final List<String> attrChanges = [];
            value.forEach((attrKey, attrValue) {
              final attrLabel = getLabel(attrKey);
              if (attrValue is Map &&
                  attrValue.containsKey('old') &&
                  attrValue.containsKey('new')) {
                attrChanges.add(
                    '$attrLabel: ${attrValue['old']} ⮕ ${attrValue['new']}');
              } else {
                attrChanges.add('$attrLabel: $attrValue');
              }
            });
            if (attrChanges.isNotEmpty) {
              changes.add('الخصائص:\n${attrChanges.join('\n')}');
            }
          } else if (value is Map &&
              value.containsKey('old') &&
              value.containsKey('new')) {
            changes.add('$label: ${value['old']} ⮕ ${value['new']}');
          } else {
            changes.add('$label: $value');
          }
        });

        return changes.join('\n');
      }
    } catch (_) {}
    return rawDescription;
  }
}
