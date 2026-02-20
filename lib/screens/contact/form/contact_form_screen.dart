import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/models/area_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/form/contact_form_desktop_layout.dart';
import 'package:mahaly/screens/contact/form/contact_form_mobile_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/user_manager.dart';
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
  String _areaError = '';
  String _balanceError = '';
  String _contactTypeError = ''; // Added for contact type error
  bool _isCredit = false;
  ContactType? _selectedContactType; // Added for selecting contact type

  List<CityModel> _cities = [];
  CityModel? _selectedCity;
  AreaModel? _selectedArea;

  final _formKey = GlobalKey<FormState>(); // Added for form validation

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.contact?.name ?? '');
    phoneNumberController =
        TextEditingController(text: widget.contact?.phone ?? '');
    addressController =
        TextEditingController(text: widget.contact?.address ?? '');

    // Get store feature settings
    final store = UserManager.store;
    final bool customersEnabled = store?.enableCustomers ?? false;
    final bool vendorsEnabled = store?.enableVendors ?? false;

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
      if (widget.contact!.areaId != null) {
        // Initialize with basic info, _fetchAreas will try to match full object
        _selectedArea = AreaModel(
          id: widget.contact!.areaId,
          name: widget.contact!.areaName ?? '',
        );
      }
    } else {
      // Adding new contact
      if (customersEnabled && !vendorsEnabled) {
        // Only customers enabled, auto-select customer
        _selectedContactType = ContactType.customer;
      } else if (vendorsEnabled && !customersEnabled) {
        // Only vendors enabled, auto-select vendor
        _selectedContactType = ContactType.vendor;
      } else {
        // Both enabled or neither enabled, use initial type or let user select
        _selectedContactType = widget.initialContactType;
      }
      initialBalanceController = TextEditingController(text: '0');
      _isCredit = false;
    }

    _fetchCities();
  }

  Future<void> _fetchCities() async {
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

            // AreaDropdown will automatically fetch areas when cityId changes
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching cities: $e');
      // Optionally set an error message to display to the user
    } finally {
      setState(() {});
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
        _contactTypeError = 'selectContactType'.tr();
      });
      return;
    }
    setState(() {
      _contactTypeError = ''; // Clear error if type is selected
      _nameError = '';
      _phoneNumberError = '';
      _cityError = '';
      _areaError = '';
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
      areaId: _selectedArea?.id,
      areaName: _selectedArea?.name,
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
          _areaError =
              response.errors['area_id'] ?? response.errors['areaId'] ?? '';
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
    // Get store feature settings
    final store = UserManager.store;
    final bool customersEnabled = store?.enableCustomers ?? false;
    final bool vendorsEnabled = store?.enableVendors ?? false;

    // Filter available contact types based on store settings
    List<ContactType> availableContactTypes = [];
    if (customersEnabled) availableContactTypes.add(ContactType.customer);
    if (vendorsEnabled) availableContactTypes.add(ContactType.vendor);

    String title;
    if (widget.contact == null) {
      title = _selectedContactType == ContactType.vendor
          ? 'addVendor'.tr()
          : _selectedContactType == ContactType.customer
              ? 'addCustomer'.tr()
              : 'addContact'.tr();
    } else {
      title = _selectedContactType == ContactType.vendor
          ? 'editVendor'.tr()
          : _selectedContactType == ContactType.customer
              ? 'editCustomer'.tr()
              : 'editContact'.tr();
    }

    return BaseScreen(
      selectable: false,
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
                areaError: _areaError,
                balanceError: _balanceError,
                contactTypeError: _contactTypeError,
                isCredit: _isCredit,
                selectedCity: _selectedCity,
                selectedArea: _selectedArea,
                isEditing: widget.contact != null,
                selectedContactType: _selectedContactType,
                availableContactTypes: availableContactTypes,
                customersEnabled: customersEnabled,
                vendorsEnabled: vendorsEnabled,
                onCityChanged: (value) => setState(() {
                  _selectedCity = value;
                  _cityError = '';
                  _selectedArea = null; // Clear area when city changes
                  // AreaDropdown will automatically fetch areas when cityId changes
                }),
                onAreaChanged: (value) => setState(() {
                  _selectedArea = value;
                  _areaError = '';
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
                areaError: _areaError,
                balanceError: _balanceError,
                contactTypeError: _contactTypeError,
                isCredit: _isCredit,
                selectedCity: _selectedCity,
                selectedArea: _selectedArea,
                isEditing: widget.contact != null,
                selectedContactType: _selectedContactType,
                availableContactTypes: availableContactTypes,
                customersEnabled: customersEnabled,
                vendorsEnabled: vendorsEnabled,
                onCityChanged: (value) => setState(() {
                  _selectedCity = value;
                  _cityError = '';
                  _selectedArea = null; // Clear area when city changes
                  // AreaDropdown will automatically fetch areas when cityId changes
                }),
                onAreaChanged: (value) => setState(() {
                  _selectedArea = value;
                  _areaError = '';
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
