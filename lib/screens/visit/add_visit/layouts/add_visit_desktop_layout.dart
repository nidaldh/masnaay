import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/common/notes_input_field.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class AddVisitDesktopLayout extends StatelessWidget {
  final TextEditingController searchController;
  final TextEditingController notesController;
  final ContactModel? selectedContact;
  final DateTime? selectedDate;
  final bool isSubmitting;
  final Function(ContactModel?) onContactSelected;
  final Function(DateTime?) onDateSelected;
  final VoidCallback onSubmit;

  const AddVisitDesktopLayout({
    super.key,
    required this.searchController,
    required this.notesController,
    required this.selectedContact,
    required this.selectedDate,
    required this.isSubmitting,
    required this.onContactSelected,
    required this.onDateSelected,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: Sizes.width_600),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Sizes.paddingAll_24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: Sizes.height_32),

              SizedBox(height: Sizes.height_12),
              ContactAutocomplete(
                onContactSelected: onContactSelected,
                selectedContact: selectedContact,
                contactTypeToAdd: ContactType.customer,
                labelText: 'selectContact',
                hintText: 'searchContacts',
              ),
              SizedBox(height: Sizes.height_32),

              DateDropdowns(
                selectedDate: selectedDate,
                onDateChanged: onDateSelected,
                title: 'selectVisitDate'.tr(),
              ),
              SizedBox(height: Sizes.height_32),

              // Notes Section
              Text(
                'notes'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: Sizes.height_12),
              NotesInputField(
                controller: notesController,
              ),
              SizedBox(height: Sizes.height_48),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : onSubmit,
                  style: ElevatedButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                  ),
                  child: isSubmitting
                      ? const CircularProgressIndicator()
                      : Text(
                          'addVisit'.tr(),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
