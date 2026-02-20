import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/contact_form_desktop_layout.dart';
import 'package:mahaly/screens/contact/contact_form_mobile_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:provider/provider.dart';

class ContactFormScreen extends StatefulWidget {
  final ContactModel? contact;

  const ContactFormScreen({super.key, this.contact});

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
  bool _isCredit = false;

  bool _isLoadingCities = false;
  List<CityModel> _cities = [];
  CityModel? _selectedCity;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.contact?.name ?? '');
    phoneNumberController =
        TextEditingController(text: widget.contact?.phone ?? '');
    addressController =
        TextEditingController(text: widget.contact?.address ?? '');
    initialBalanceController = TextEditingController(text: '0');

    // Set selected city from contact if available
    if (widget.contact?.cityId != null) {
      _selectedCity = CityModel(
        id: widget.contact!.cityId,
        name: widget.contact!.cityName ?? '',
      );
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

          // If we have a city ID from the contact but no selected city yet,
          // find and select that city from the fetched list
          if (widget.contact?.cityId != null) {
            final cityMatch = _cities.firstWhere(
              (city) => city.id == widget.contact!.cityId,
              orElse: () => CityModel(
                  id: widget.contact!.cityId,
                  name: widget.contact!.cityName ?? ''),
            );
            _selectedCity = cityMatch;
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching cities: $e');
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
    final provider = Provider.of<ContactProvider>(context, listen: false);
    FailedResponseModel? response;

    if (widget.contact == null) {
      // Parse and adjust the balance based on credit/debit selection
      double balance = double.tryParse(initialBalanceController.text) ?? 0;
      if (_isCredit) {
        balance = -balance; // Make negative for credit (لهم)
      }

      final newContact = ContactModel(
        name: nameController.text,
        phone: phoneNumberController.text,
        cityId: _selectedCity?.id,
        cityName: _selectedCity?.name,
        address: addressController.text,
        balance: balance,
        type: ContactType.customer,
      );
      response = await provider.addContact(newContact);
    } else {
      final updatedContact = ContactModel(
        id: widget.contact!.id,
        name: nameController.text,
        phone: phoneNumberController.text,
        cityId: _selectedCity?.id,
        cityName: _selectedCity?.name,
        address: addressController.text,
        type: ContactType.customer,
      );
      response = await provider.updateContact(context, updatedContact);
    }

    if (response != null) {
      setState(() {
        _nameError = response!.errors['name'] ?? '';
        _phoneNumberError = response.errors['phoneNumber'] ?? '';
        _cityError = response.errors['city_id'] ?? '';
        _balanceError = response.errors['balance'] ?? '';
      });
    } else {
      GoRouter.of(context).pop('updated');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.contact == null ? 'إضافة جهة اتصال' : 'تعديل جهة اتصال',
      body: Consumer<ContactProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ResponsiveBuilder(
            mobileBuilder: (context) => ContactFormMobileLayout(
              nameController: nameController,
              phoneNumberController: phoneNumberController,
              addressController: addressController,
              initialBalanceController: initialBalanceController,
              nameError: _nameError,
              phoneNumberError: _phoneNumberError,
              cityError: _cityError,
              balanceError: _balanceError,
              isCredit: _isCredit,
              selectedCity: _selectedCity,
              isEditing: widget.contact != null,
              onCityChanged: (value) => setState(() {
                _selectedCity = value;
                _cityError = '';
              }),
              onCreditChanged: (value) => setState(() => _isCredit = value!),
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
              isCredit: _isCredit,
              selectedCity: _selectedCity,
              isEditing: widget.contact != null,
              onCityChanged: (value) => setState(() {
                _selectedCity = value;
                _cityError = '';
              }),
              onCreditChanged: (value) => setState(() => _isCredit = value!),
              onSubmit: _handleSubmit,
            ),
          );
        },
      ),
    );
  }
}
