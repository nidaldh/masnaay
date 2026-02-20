import 'package:flutter/material.dart';
import 'package:mahaly/providers/visit_provider.dart';
import 'package:mahaly/models/visit_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/visit/add_visit/layouts/add_visit_mobile_layout.dart';
import 'package:mahaly/screens/visit/add_visit/layouts/add_visit_desktop_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:easy_localization/easy_localization.dart';

class AddVisitScreen extends StatefulWidget {
  const AddVisitScreen({super.key});

  @override
  _AddVisitScreenState createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  late TextEditingController _searchController;
  late TextEditingController _notesController;
  ContactModel? _selectedContact;
  DateTime? _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onContactSelected(ContactModel? contact) {
    setState(() {
      _selectedContact = contact;
    });
  }

  void _onDateSelected(DateTime? date) {
    setState(() {
      _selectedDate = date;
    });
  }

  Future<void> _submitVisit() async {
    if (_selectedContact == null || _selectedDate == null) {
      errorSnackBar(context, 'contactRequired'.tr());
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final visit = VisitModel(
      contactId: _selectedContact!.id,
      visitDate: _selectedDate!,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    try {
      final result = await context.read<VisitProvider>().createVisit(visit);

      if (result == null) {
        successSnackBar(context, 'visitAddedSuccessfully'.tr());
        Navigator.of(context).pop(true);
      } else {
        errorSnackBar(context, 'failedToAddVisit'.tr());
      }
    } catch (e) {
      errorSnackBar(context, 'failedToAddVisit'.tr());
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'addVisit'.tr(),
      body: ResponsiveBuilder(
        mobileBuilder: (context) => AddVisitMobileLayout(
          searchController: _searchController,
          notesController: _notesController,
          selectedContact: _selectedContact,
          selectedDate: _selectedDate,
          isSubmitting: _isSubmitting,
          onContactSelected: _onContactSelected,
          onDateSelected: _onDateSelected,
          onSubmit: _submitVisit,
        ),
        desktopBuilder: (context) => AddVisitDesktopLayout(
          searchController: _searchController,
          notesController: _notesController,
          selectedContact: _selectedContact,
          selectedDate: _selectedDate,
          isSubmitting: _isSubmitting,
          onContactSelected: _onContactSelected,
          onDateSelected: _onDateSelected,
          onSubmit: _submitVisit,
        ),
      ),
    );
  }
}
