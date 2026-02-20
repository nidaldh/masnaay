import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/form/contact_form_desktop_layout.dart';
import 'package:mahaly/screens/contact/form/contact_form_mobile_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:provider/provider.dart';

class ContactFormScreen extends StatefulWidget {
  final ContactModel? contact;
  final ContactType? initialContactType;

  const ContactFormScreen({
    super.key,
    this.contact,
    this.initialContactType,
  });

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  late TextEditingController nameController;
  late TextEditingController phoneNumberController;
  late TextEditingController addressController;
  late TextEditingController initialBalanceController;
  String _nameError = '';
  String _phoneNumberError = '';
  String _cityError = '';
  String _balanceError = '';
  String _contactTypeError = ''; // Added for contact type error
  bool _isCredit = false;
  ContactType? _selectedContactType; // Added for selecting contact type

  bool _isLoadingCities = false;
  List<CityModel> _cities = [];
  CityModel? _selectedCity;

  final _formKey = GlobalKey<FormState>(); // Added for form validation

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.contact?.name ?? '');
    phoneNumberController =
        TextEditingController(text: widget.contact?.phone ?? '');
    addressController =
        TextEditingController(text: widget.contact?.address ?? '');

    if (widget.contact != null) {
      // Editing existing contact
      _selectedContactType = widget.contact!.type;
      initialBalanceController = TextEditingController(
          text: widget.contact!.balance.abs().toStringAsFixed(2));
      _isCredit = widget.contact!.balance < 0;
      if (widget.contact!.cityId != null) {
        // Initialize with basic info, _fetchCities will try to match full object
        _selectedCity = CityModel(
          id: widget.contact!.cityId,
          name: widget.contact!.cityName ?? '',
        );
      }
    } else {
      // Adding new contact
      _selectedContactType =
          widget.initialContactType; // Can be null, user must select
      initialBalanceController = TextEditingController(text: '0');
      _isCredit = false;
    }

    _fetchCities();
  }

  Future<void> _fetchCities() async {
    setState(() {
      _isLoadingCities = true;
    });

    try {
      final response = await ApiClient.get('/api/v1/cities');
      if (response.statusCode == 200) {
        final List<dynamic> citiesData = response.data['cities'];
        setState(() {
          _cities = citiesData
              .map((cityData) => CityModel.fromJson(cityData))
              .toList();

          // If editing and have a cityId, try to match it with the fetched list
          if (widget.contact?.cityId != null && _selectedCity != null) {
            final cityMatch = _cities.firstWhere(
              (city) => city.id == widget.contact!.cityId,
              // orElse: () => _selectedCity!, // Keep the initially set _selectedCity if no exact match
              // Or, if a full match is preferred and _selectedCity was just a placeholder:
              orElse: () =>
                  CityModel(id: _selectedCity!.id, name: _selectedCity!.name),
            );
            _selectedCity = cityMatch;
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching cities: $e');
      // Optionally set an error message to display to the user
    } finally {
      setState(() {
        _isLoadingCities = false;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneNumberController.dispose();
    addressController.dispose();
    initialBalanceController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return; // Form validation failed
    }
    if (_selectedContactType == null) {
      setState(() {
        _contactTypeError = 'Please select a contact type.';
      });
      return;
    }
    setState(() {
      _contactTypeError = ''; // Clear error if type is selected
      _nameError = '';
      _phoneNumberError = '';
      _cityError = '';
      _balanceError = '';
    });

    final provider = Provider.of<ContactProvider>(context, listen: false);
    FailedResponseModel? response;

    double balance = double.tryParse(initialBalanceController.text) ?? 0;
    if (initialBalanceController.text.isEmpty) {
      balance = 0; // Treat empty as zero
    }
    if (_isCredit) {
      balance = -balance.abs(); // Ensure it's negative if credit
    } else {
      balance = balance.abs(); // Ensure it's positive if debit
    }

    final contactModel = ContactModel(
      id: widget.contact?.id,
      name: nameController.text,
      phone: phoneNumberController.text,
      cityId: _selectedCity?.id,
      cityName: _selectedCity?.name,
      address: addressController.text,
      balance: balance,
      // Balance is now included for both add and update
      type: _selectedContactType!,
    );

    if (widget.contact == null) {
      response = await provider.addContact(contactModel);
    } else {
      response = await provider.updateContact(context, contactModel);
    }

    if (mounted) {
      if (response != null) {
        setState(() {
          _nameError = response!.errors['name'] ?? '';
          _phoneNumberError = response.errors['phone'] ??
              response.errors['phoneNumber'] ??
              ''; // Accommodate different key from API
          _cityError =
              response.errors['city_id'] ?? response.errors['cityId'] ?? '';
          _balanceError = response.errors['balance'] ?? '';
          _contactTypeError = response.errors['type'] ?? '';
        });
      } else {
        GoRouter.of(context).pop(true); // Pop with a success indicator
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String title;
    if (widget.contact == null) {
      title = _selectedContactType == ContactType.vendor
          ? 'إضافة مورد'
          : _selectedContactType == ContactType.customer
              ? 'إضافة عميل'
              : 'إضافة جهة اتصال';
    } else {
      title = _selectedContactType == ContactType.vendor
          ? 'تعديل مورد'
          : _selectedContactType == ContactType.customer
              ? 'تعديل عميل'
              : 'تعديل جهة اتصال';
    }

    return BaseScreen(
      title: title,
      body: Consumer<ContactProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Form(
            // Wrap with Form widget
            key: _formKey,
            child: ResponsiveBuilder(
              mobileBuilder: (context) => ContactFormMobileLayout(
                nameController: nameController,
                phoneNumberController: phoneNumberController,
                addressController: addressController,
                initialBalanceController: initialBalanceController,
                nameError: _nameError,
                phoneNumberError: _phoneNumberError,
                cityError: _cityError,
                balanceError: _balanceError,
                contactTypeError: _contactTypeError,
                isCredit: _isCredit,
                selectedCity: _selectedCity,
                isEditing: widget.contact != null,
                selectedContactType: _selectedContactType,
                availableContactTypes: ContactType.values,
                onCityChanged: (value) => setState(() {
                  _selectedCity = value;
                  _cityError = '';
                }),
                onCreditChanged: (value) =>
                    setState(() => _isCredit = value ?? false),
                onContactTypeChanged: (value) {
                  setState(() {
                    _selectedContactType = value;
                    _contactTypeError = '';
                  });
                },
                onSubmit: _handleSubmit,
              ),
              desktopBuilder: (context) => ContactFormDesktopLayout(
                nameController: nameController,
                phoneNumberController: phoneNumberController,
                addressController: addressController,
                initialBalanceController: initialBalanceController,
                nameError: _nameError,
                phoneNumberError: _phoneNumberError,
                cityError: _cityError,
                balanceError: _balanceError,
                contactTypeError: _contactTypeError,
                isCredit: _isCredit,
                selectedCity: _selectedCity,
                isEditing: widget.contact != null,
                selectedContactType: _selectedContactType,
                availableContactTypes: ContactType.values,
                onCityChanged: (value) => setState(() {
                  _selectedCity = value;
                  _cityError = '';
                }),
                onCreditChanged: (value) =>
                    setState(() => _isCredit = value ?? false),
                onContactTypeChanged: (value) {
                  setState(() {
                    _selectedContactType = value;
                    _contactTypeError = '';
                  });
                },
                onSubmit: _handleSubmit,
              ),
            ),
          );
        },
      ),
    );
  }
}
