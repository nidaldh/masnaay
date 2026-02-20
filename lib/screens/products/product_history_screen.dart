import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:shimmer/shimmer.dart';

class ProductHistoryScreen extends StatefulWidget {
  final dynamic productId;

  const ProductHistoryScreen({super.key, required this.productId});

  @override
  _ProductHistoryScreenState createState() => _ProductHistoryScreenState();
}

class _ProductHistoryScreenState extends State<ProductHistoryScreen> {
  bool isLoading = false;
  List<ProductHistory> productHistory = [];

  @override
  void initState() {
    super.initState();
    fetchProductHistory();
  }

  Future<void> fetchProductHistory() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await ApiService().getRequest(
        '/api/v1/products/${widget.productId}/history',
      );
      if (response.statusCode == 200) {
        setState(() {
          productHistory = (response.data['productHistory'] as List)
              .map((json) => ProductHistory.fromJson(json))
              .toList();
        });
      } else {
        errorSnackBar('فشل في جلب سجل المنتج');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
      errorSnackBar('حدث خطأ أثناء جلب سجل المنتج. يرجى المحاولة مرة أخرى.');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'سجل المنتج',
      body: RefreshIndicator(
        onRefresh: fetchProductHistory,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) => const HistoryItemShimmer(),
      );
    }

    if (productHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off,
                size: Sizes.iconSize_60, color: Colors.grey[400]),
            SizedBox(height: Sizes.size_16),
            Text(
              'لا يوجد سجل لهذا المنتج',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      itemCount: productHistory.length,
      separatorBuilder: (context, index) => SizedBox(height: Sizes.height_10),
      itemBuilder: (context, index) {
        final history = productHistory[index];
        return _HistoryItem(history: history);
      },
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final ProductHistory history;

  const _HistoryItem({required this.history});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _HistoryTypeChip(type: history.type),
                const Spacer(),
                Icon(
                  _getTypeIcon(history.type),
                  color: theme.primaryColor,
                  size: Sizes.iconSize_20,
                ),
              ],
            ),
            SizedBox(height: Sizes.height_10),
            Text(
              cleanDescription(history.description),
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.4,
              ),
            ),
            SizedBox(height: Sizes.height_10),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: Sizes.iconSize_10,
                  color: Colors.grey[600],
                ),
                SizedBox(width: Sizes.size_5),
                Text(
                  _formatDate(history.createdAt),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: Sizes.textSize_12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String cleanDescription(String rawDescription) {
    try {
      final firstBraceIndex = rawDescription.indexOf('{');
      final firstBracketIndex = rawDescription.indexOf('[');

      // If no JSON structure found, return raw description
      if (firstBraceIndex == -1 && firstBracketIndex == -1) {
        return rawDescription;
      }

      // Determine if we're dealing with an array or object
      final isArray = firstBracketIndex != -1 &&
          (firstBraceIndex == -1 || firstBracketIndex < firstBraceIndex);

      final startIndex = isArray ? firstBracketIndex : firstBraceIndex;
      final endIndex = isArray
          ? rawDescription.lastIndexOf(']')
          : rawDescription.lastIndexOf('}');

      final rawJson = rawDescription.substring(startIndex, endIndex + 1);
      final dynamic jsonData = jsonDecode(rawJson);

      print(jsonData);
      // Handle array case
      if (jsonData is List) {
        print(jsonData);
        return 'تغيرات متعددة:\n${jsonData.join('\n')}';
      }

      // Handle object case
      if (jsonData is Map<String, dynamic>) {
        String newValues = 'جديد:\n';
        String oldValues = 'قديم:\n';
         dynamic attributes;
        if (jsonData['attributes'] != null) {
          if (jsonData['attributes'] is Map<String, dynamic>) {
            attributes = jsonData['attributes'];
          }
        }

        final dataArabicNames = {
          "name": "الاسم",
          "salePrice": "السعر",
          "quantity": "الكمية",
          "isCountable": "قابل للعد",
          "costPrice": "سعر التكلفة",
        };

        jsonData.remove('attributes');
        jsonData.forEach((key, value) {
          if (dataArabicNames[key] != null) {
            if (value is Map) {
              if (value['new'] != null) {
                newValues += '${dataArabicNames[key]}: ${value['new']} \n';
                oldValues += '${dataArabicNames[key]}: ${value['old']} \n';
                return;
              }
            }
            newValues += '${dataArabicNames[key]}: $value \n';
          }
        });

        if (attributes != null) {
          UserManager.store!.productAttributes?.forEach((element) {
            if (attributes['new'] != null) {
              if (attributes['new'][element.key] != null) {
                newValues +=
                    ' ${element.name}: ${attributes['new'][element.key]} \n';
                if (attributes['old'] is Map &&
                    attributes['old'][element.key] != null) {
                  oldValues +=
                      ' ${element.name}: ${attributes['old'][element.key]} \n';
                }
              }
            } else if (attributes[element.key] != null) {
              newValues += '${element.name}: ${attributes[element.key]} \n';
            }
          });
        }

        return '$newValues\n$oldValues';
      }

      return rawDescription;
    } catch (e, s) {
      debugPrint(s.toString());
      return rawDescription;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'creation':
        return Icons.add_circle_outline;
      case 'update':
        return Icons.edit_outlined;
      case 'deletion':
        return Icons.delete_outline;
      default:
        return Icons.history_outlined;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return dateFormatter.format(date);
    } catch (e) {
      return dateString;
    }
  }
}

class _HistoryTypeChip extends StatelessWidget {
  final String type;

  const _HistoryTypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chipData = _getChipData();

    return Chip(
      label: Text(
        chipData.label,
        style: TextStyle(
          color: chipData.textColor ?? theme.colorScheme.onPrimary,
          fontSize: Sizes.textSize_12,
        ),
      ),
      backgroundColor: chipData.backgroundColor ?? theme.primaryColor,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  ({String label, Color? backgroundColor, Color? textColor}) _getChipData() {
    switch (type) {
      case 'creation':
        return (
          label: 'إنشاء جديد',
          backgroundColor: Colors.green[100],
          textColor: Colors.green[800]
        );
      case 'update':
        return (
          label: 'تحديث',
          backgroundColor: Colors.blue[100],
          textColor: Colors.blue[800]
        );
      case 'deletion':
        return (
          label: 'حذف',
          backgroundColor: Colors.red[100],
          textColor: Colors.red[800]
        );
      default:
        return (
          label: type,
          backgroundColor: Colors.grey[200],
          textColor: Colors.grey[800]
        );
    }
  }
}

class HistoryItemShimmer extends StatelessWidget {
  const HistoryItemShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_8,
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: Sizes.height_120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
        ),
      ),
    );
  }
}

class ProductHistory {
  final int id;
  final String productId;
  final int storeId;
  final String description;
  final String type;
  final int userId;
  final String createdAt;

  ProductHistory({
    required this.id,
    required this.productId,
    required this.storeId,
    required this.description,
    required this.type,
    required this.userId,
    required this.createdAt,
  });

  factory ProductHistory.fromJson(Map<String, dynamic> json) {
    return ProductHistory(
      id: json['id'],
      productId: json['product_id'],
      storeId: json['store_id'],
      description: json['description'],
      type: json['type'],
      userId: json['user_id'],
      createdAt: json['created_at'],
    );
  }
}
