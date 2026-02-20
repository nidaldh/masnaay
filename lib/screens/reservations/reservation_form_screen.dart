import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/reservation/reservation.dart';
import 'package:mahaly/models/response/failed_response_model.dart'; // Added import
import 'package:mahaly/screens/base_screen.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/contact_model.dart';
import '../../models/product/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/reservation_provider.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/snack_bar.dart';
import '../../widgets/common/payment_widgets.dart';
import 'mobile_reservation_form.dart';
import 'desktop_reservation_form.dart';

class ReservationFormScreen extends StatefulWidget {
  final String? reservationId;

  const ReservationFormScreen({super.key, this.reservationId});

  bool get isEditing => reservationId != null;

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productSearchController = TextEditingController();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();
  final _priceController = TextEditingController();

  ContactModel? _selectedContact;
  ProductModel? _selectedProduct;
  DateTime? _startDate;
  DateTime? _endDate;
  double _totalPrice = 0;

  bool _isLoading = false;
  bool _isLoadingProductReservations = false;
  String? _error;
  Map<String, dynamic> _formErrors = {}; // Added state for form errors

  // Product reservations
  List<Reservation> _productReservations = [];

  late ProductProvider _productProvider;
  late ReservationProvider _reservationProvider;

  // Payment methods state
  bool _showPaymentSection = false;

  @override
  void initState() {
    super.initState();
    // Initialize dates as null to ensure user selects them
    _startDate = null;
    _endDate = null;

    _productProvider = context.read<ProductProvider>();
    _reservationProvider = context.read<ReservationProvider>();

    // Update initial total price and add listeners
    _quantityController.addListener(_updateTotalPrice);
    _priceController.addListener(_updateTotalPrice);

    if (widget.isEditing) {
      _loadExistingData();
    }
  }

  void _updateTotalPrice() {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0;

    if (mounted) {
      setState(() {
        _totalPrice = quantity * price;
      });

      // Update the total price in the reservation provider
      _reservationProvider.setTotalPrice(_totalPrice);
    }
  }

  Future<void> _loadExistingData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final id = int.parse(widget.reservationId!);
      final reservationProvider = context.read<ReservationProvider>();

      if (reservationProvider.selectedReservation?.id != id) {
        await reservationProvider.fetchReservationDetails(reservationId: id);
      }

      final reservation = reservationProvider.selectedReservation;

      if (reservation != null && mounted) {
        try {
          _selectedProduct = _productProvider.products
              .firstWhere((p) => p.id == reservation.productId);
        } catch (e) {
          _selectedProduct = ProductModel(
              id: reservation.productId,
              name: 'منتج غير معروف (ID: ${reservation.productId})',
              quantity: 0,
              salePrice: 0);
        }

        setState(() {
          _quantityController.text = reservation.quantity.toString();
          _startDate = reservation.reservationStartDate;
          _endDate = reservation.reservationEndDate;
          _notesController.text = reservation.notes ?? '';
          // _selectedContact = ContactModel(
          //   id: reservation.contactId,
          //   name: reservation.contactName ?? 'غير معروف',
          //   phoneNumber: '',
          //   email: '',
          // );
          _selectedContact = reservation.contact;
          _priceController.text = reservation.price.toString();
          _isLoading = false;
        });

        // Update the contact in the reservation provider
        _reservationProvider.setContact(_selectedContact);

        // Update the total price
        _updateTotalPrice();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'خطأ في تحميل بيانات الحجز: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _productSearchController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _handleBarcodeDetected(String barcode) {
    try {
      final product = _productProvider.products.firstWhere(
        (p) => p.id == barcode,
        orElse: () => throw Exception('لم يتم العثور على منتج بهذا الباركود'),
      );

      setState(() {
        _selectedProduct = product;
        _productSearchController.text = product.name;
      });
    } catch (e) {
      errorSnackBar(e.toString());
    }
  }

  // Fetch active reservations for the selected product
  Future<void> _fetchProductReservations(String productId) async {
    if (!mounted) return;

    setState(() {
      _isLoadingProductReservations = true;
      _productReservations = [];
    });

    try {
      // Call the new API endpoint to get product-specific reservations
      // Only fetch active reservations
      await _reservationProvider.fetchProductReservations(
        productId: productId,
        status: 'active',
      );

      if (mounted) {
        setState(() {
          _productReservations =
              _reservationProvider.filteredProductReservations;
          _isLoadingProductReservations = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingProductReservations = false;
        });

        // Don't show error to user, just fail silently for this feature
        print('Error fetching product reservations: $e');
      }
    }
  }

  void _togglePaymentSection() {
    setState(() {
      _showPaymentSection = !_showPaymentSection;
    });
  }

  // Show payment options in a bottom sheet
  Future<void> _showPaymentOptions() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProduct == null) {
      errorSnackBar('الرجاء اختيار منتج.');
      return;
    }

    if (_selectedContact == null) {
      errorSnackBar('الرجاء اختيار جهة اتصال.');
      return;
    }

    if (_startDate == null || _endDate == null) {
      errorSnackBar('الرجاء تحديد تاريخ البدء والانتهاء.');
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      errorSnackBar('تاريخ الانتهاء يجب أن يكون بعد تاريخ البدء.');
      return;
    }

    // Update reservation provider with contact and total price
    _reservationProvider.setContact(_selectedContact);
    _reservationProvider.setTotalPrice(_totalPrice);

    // Show payment bottom sheet
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(15),
        ),
      ),
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: PaymentBottomSheet(
            title: 'دفع الحجز',
            onConfirm: _submitForm,
            totalAmount: _totalPrice,
            provider: _reservationProvider,
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProduct == null) {
      errorSnackBar('الرجاء اختيار منتج.');
      return;
    }

    if (_selectedContact == null) {
      errorSnackBar('الرجاء اختيار جهة اتصال.');
      return;
    }

    if (_startDate == null || _endDate == null) {
      errorSnackBar('الرجاء تحديد تاريخ البدء والانتهاء.');
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      errorSnackBar('تاريخ الانتهاء يجب أن يكون بعد تاريخ البدء.');
      return;
    }

    // Validate payment if payment amount is greater than 0
    if (_reservationProvider.paymentTotal > 0) {
      if (!_reservationProvider.validatePayment()) {
        errorSnackBar(
            _reservationProvider.errorMessages ?? 'خطأ في معلومات الدفع');
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _formErrors.clear(); // Clear previous errors
    });

    final data = {
      'product_id': _selectedProduct!.id,
      'contact_id': _selectedContact!.id,
      'quantity': int.tryParse(_quantityController.text) ?? 0,
      'reservation_start_date': _startDate!.toIso8601String(),
      'reservation_end_date': _endDate!.toIso8601String(),
      'price': double.tryParse(_priceController.text) ?? 0,
      'total_price': _totalPrice,
      'notes': _notesController.text,
    };

    bool success = false; // Initialize success

    try {
      // Start try block here
      if (widget.isEditing) {
        success = await _reservationProvider.editReservation(
          reservationId: int.parse(widget.reservationId!),
          data: data,
        );
      } else {
        success = await _reservationProvider.addReservation(data: data);
      }
    } catch (e) {
      // Catch block applies to both edit and add
      // success remains false
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (e is FailedResponseModel) {
            _formErrors = e.errors;
            // Optionally show a general message too, or let field errors speak
            errorSnackBar(e.message ?? 'الرجاء التحقق من الحقول المدخلة.');
          } else {
            _error =
                _reservationProvider.submissionError ?? 'حدث خطأ غير معروف.';
            errorSnackBar(_error!); // Show general error
          }
        });
      }
      return; // Stop execution if error occurred
    }
    // No 'finally' needed here as setState is conditional on success below

    if (mounted) {
      setState(() {
        _isLoading =
            false; // Set loading false regardless of success/failure *after* try-catch
      });

      if (success) {
        _formErrors.clear(); // Clear errors on success
        successSnackBar(widget.isEditing
            ? 'تم تعديل الحجز بنجاح.'
            : 'تم إضافة الحجز بنجاح.');
        context.pop();
      }
      // Removed the else block as errors are handled in the catch block now
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.isEditing ? 'تعديل حجز' : 'إضافة حجز جديد',
      actions: [],
      body: _isLoading && widget.isEditing && _selectedProduct == null
          ? const Center(child: CircularProgressIndicator())
          : ResponsiveBuilder(
              mobileBuilder: (context) => MobileReservationForm(
                formKey: _formKey,
                isEditing: widget.isEditing,
                isLoading: _isLoading,
                error: _error, // Keep general error display if needed
                formErrors: _formErrors, // Pass form errors
                productSearchController: _productSearchController,
                quantityController: _quantityController,
                notesController: _notesController,
                priceController: _priceController,
                totalPrice: _totalPrice,
                selectedProduct: _selectedProduct,
                selectedContact: _selectedContact,
                startDate: _startDate,
                endDate: _endDate,
                onProductSelected: (product) {
                  setState(() {
                    _selectedProduct = product;

                    // Set the price from reservationPrice if available, otherwise use salePrice
                    if (product?.reservationPrice != null) {
                      _priceController.text =
                          product!.reservationPrice.toString();
                    } else {
                      _priceController.text =
                          product?.salePrice.toString() ?? '';
                    }
                  });

                  // Clear previous product reservations if no product selected
                  if (product == null) {
                    setState(() {
                      _productReservations = [];
                    });
                    _reservationProvider.clearProductReservations();
                  } else {
                    // Fetch active reservations for this product
                    _fetchProductReservations(product.id);
                  }

                  _productSearchController.clear();
                  FocusScope.of(context).unfocus();
                },
                onContactSelected: (contact) {
                  setState(() {
                    _selectedContact = contact;
                  });

                  // Update the contact in the reservation provider
                  _reservationProvider.setContact(contact);
                },
                onBarcodeDetected: _handleBarcodeDetected,
                onStartDateChanged: (date) {
                  setState(() {
                    _startDate = date;
                  });
                },
                onEndDateChanged: (date) {
                  setState(() {
                    _endDate = date;
                  });
                },
                onSubmit: _showPaymentOptions,
                showPaymentOptions: true,
              ),
              desktopBuilder: (context) => DesktopReservationForm(
                formKey: _formKey,
                isEditing: widget.isEditing,
                isLoading: _isLoading,
                error: _error, // Keep general error display if needed
                formErrors: _formErrors, // Pass form errors
                productSearchController: _productSearchController,
                quantityController: _quantityController,
                notesController: _notesController,
                priceController: _priceController,
                totalPrice: _totalPrice,
                selectedProduct: _selectedProduct,
                selectedContact: _selectedContact,
                startDate: _startDate,
                endDate: _endDate,
                productReservations: _productReservations,
                isLoadingReservations: _isLoadingProductReservations,
                onProductSelected: (product) {
                  setState(() {
                    _selectedProduct = product;

                    if (product?.reservationPrice != null) {
                      _priceController.text =
                          product!.reservationPrice.toString();
                    } else {
                      _priceController.text =
                          product?.salePrice.toString() ?? '';
                    }
                  });

                  // Clear previous product reservations if no product selected
                  if (product == null) {
                    setState(() {
                      _productReservations = [];
                    });
                    _reservationProvider.clearProductReservations();
                  } else {
                    // Fetch active reservations for this product
                    _fetchProductReservations(product.id);
                  }

                  _productSearchController.clear();
                  FocusScope.of(context).unfocus();
                },
                onContactSelected: (contact) {
                  setState(() {
                    _selectedContact = contact;
                  });

                  // Update the contact in the reservation provider
                  _reservationProvider.setContact(contact);
                },
                onBarcodeDetected: _handleBarcodeDetected,
                onStartDateChanged: (date) {
                  setState(() {
                    _startDate = date;
                  });
                },
                onEndDateChanged: (date) {
                  setState(() {
                    _endDate = date;
                  });
                },
                onSubmit: _showPaymentOptions,
                showPaymentOptions: true,
              ),
            ),
    );
  }
}
