import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class MobileReturnListLayout extends StatelessWidget {
  final List<ReturnModel> returns;
  const MobileReturnListLayout({super.key, required this.returns});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      itemCount: returns.length,
      separatorBuilder: (_, __) => SizedBox(height: Sizes.height_12),
      itemBuilder: (context, index) {
        final returnModel = returns[index];
        return _buildReturnCard(context, returnModel);
      },
    );
  }

  Widget _buildReturnCard(BuildContext context, ReturnModel returnModel) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          if (returnModel.id != null) {
            navigateTo('/return/${returnModel.id}');
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Return Type Badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: Sizes.paddingAll_6,
                    ),
                    decoration: BoxDecoration(
                      color: returnModel.returnType == ReturnType.customer
                          ? Colors.blue.shade100
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          returnModel.returnType == ReturnType.customer
                              ? Icons.person_outline
                              : Icons.business_outlined,
                          size: 16,
                          color: returnModel.returnType == ReturnType.customer
                              ? Colors.blue.shade700
                              : Colors.green.shade700,
                        ),
                        SizedBox(width: Sizes.width_4),
                        Text(
                          returnModel.returnTypeDisplay,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: returnModel.returnType == ReturnType.customer
                                ? Colors.blue.shade700
                                : Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Return ID
                  if (returnModel.id != null)
                    Text(
                      '#${returnModel.id}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),

              SizedBox(height: Sizes.height_12),

              // Contact Info
              if (returnModel.contactName != null) ...[
                Row(
                  children: [
                    Icon(
                      Icons.account_circle_outlined,
                      size: 18,
                      color: Colors.grey.shade600,
                    ),
                    SizedBox(width: Sizes.width_8),
                    Text(
                      returnModel.contactName!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Sizes.height_8),
              ],

              // Processing Method
              Row(
                children: [
                  Icon(
                    returnModel.isNoteOnly
                        ? Icons.note_outlined
                        : Icons.inventory_2_outlined,
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Text(
                    returnModel.isNoteOnly
                        ? 'returnWithNoteOnly'.tr()
                        : 'returnWithProducts'.tr().replaceAll(
                            '{count}', returnModel.products.length.toString()),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),

              SizedBox(height: Sizes.height_8),

              // Date
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Text(
                    dateFormatter.format(returnModel.date),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),

              SizedBox(height: Sizes.height_12),

              // Amount and Notes Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Total Amount
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'finalTotal'.tr(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        numberFormatter.format(returnModel.netTotal),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                    ],
                  ),

                  // Notes indicator
                  if (returnModel.notes != null &&
                      returnModel.notes!.isNotEmpty)
                    Container(
                      padding: EdgeInsets.all(Sizes.paddingAll_8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.note_outlined,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),

              // Notes preview (if exists)
              if (returnModel.notes != null &&
                  returnModel.notes!.isNotEmpty) ...[
                SizedBox(height: Sizes.height_8),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    returnModel.notes!.length > 100
                        ? '${returnModel.notes!.substring(0, 100)}...'
                        : returnModel.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
