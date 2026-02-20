import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/models/contact_model.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/vendor/vendor_form_mobile_layout.dart';
import 'package:mahaly/screens/vendor/vendor_form_desktop_layout.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/models/city_model.dart';

class VendorFormScreen extends StatefulWidget {
  final ContactModel? vendor;

  const VendorFormScreen({super.key, this.vendor});

  @override
  _VendorFormScreenState createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends State<VendorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _balanceController =
      TextEditingController(text: '0');
  bool isLoading = false;
  bool isLoadingCities = false;
  CityModel? _selectedCity;
  bool _isCredit = false;
  String? _nameError;
  String? _phoneError;
  String? _addressError;
  String? _balanceError;
  String? _cityError;

  @override
  void initState() {
    super.initState();
    if (widget.vendor != null) {
      _nameController.text = widget.vendor!.name;
      _phoneController.text = widget.vendor!.phone;
      _addressController.text = widget.vendor!.address ?? '';
      _balanceController.text = widget.vendor!.balance.toString();
      _isCredit = widget.vendor!.balance < 0;
      if (widget.vendor!.cityId != null) {
        _selectedCity = CityModel(
          id: widget.vendor!.cityId,
          name: widget.vendor!.cityName ?? '',
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
        _nameError = null;
        _phoneError = null;
        _addressError = null;
        _balanceError = null;
        _cityError = null;
      });
      double balance = double.tryParse(_balanceController.text) ?? 0;
      if (_isCredit) {
        balance = -balance;
      }
      final vendor = ContactModel(
        id: widget.vendor?.id,
        name: _nameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        cityId: _selectedCity?.id,
        cityName: _selectedCity?.name,
        balance: balance,
        type: ContactType.vendor,
      );
      try {
        final vendorProvider =
            Provider.of<ContactProvider>(context, listen: false);
        if (widget.vendor == null) {
          await vendorProvider.addVendor(vendor);
        } else {
          await vendorProvider.updateVendor(vendor);
        }
        GoRouter.of(context).pop(true);
      } catch (e) {
        // Optionally set error messages here
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.vendor == null ? 'إضافة مورد' : 'تحديث مورد',
      body: ResponsiveBuilder(
        mobileBuilder: (context) => VendorFormMobileLayout(
          nameController: _nameController,
          phoneController: _phoneController,
          addressController: _addressController,
          balanceController: _balanceController,
          isCredit: _isCredit,
          isLoading: isLoading,
          isLoadingCities: isLoadingCities,
          formKey: _formKey,
          onSubmit: _submitForm,
          selectedCity: _selectedCity,
          nameError: _nameError,
          phoneError: _phoneError,
          addressError: _addressError,
          balanceError: _balanceError,
          cityError: _cityError,
          onCityChanged: (value) => setState(() {
            _selectedCity = value;
            _cityError = null;
          }),
          onCreditChanged: (value) => setState(() => _isCredit = value!),
          isEdit: widget.vendor != null,
        ),
        desktopBuilder: (context) => VendorFormDesktopLayout(
          nameController: _nameController,
          phoneController: _phoneController,
          addressController: _addressController,
          balanceController: _balanceController,
          isCredit: _isCredit,
          isLoading: isLoading,
          isLoadingCities: isLoadingCities,
          formKey: _formKey,
          onSubmit: _submitForm,
          selectedCity: _selectedCity,
          nameError: _nameError,
          phoneError: _phoneError,
          addressError: _addressError,
          balanceError: _balanceError,
          cityError: _cityError,
          onCityChanged: (value) => setState(() {
            _selectedCity = value;
            _cityError = null;
          }),
          onCreditChanged: (value) => setState(() => _isCredit = value!),
          isEdit: widget.vendor != null,
        ),
      ),
    );
  }
}
