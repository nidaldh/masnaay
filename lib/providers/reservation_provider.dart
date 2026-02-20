import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';

import 'package:mahaly/models/response/failed_response_model.dart';
import '../models/reservation/reservation.dart';
import '../models/reservation/reservation_detail.dart';
import '../models/reservation/reservation_status.dart';
import '../services/reservation_api_service.dart';
import '../const/payment_type_enum.dart';
import '../models/check_model.dart';
import '../models/contact_model.dart';
import 'base_payment_provider.dart';

class ReservationProvider extends BasePaymentProvider {
  final ReservationApiService _apiService = ReservationApiService();

  // --- Reservation Specific State ---
  List<Reservation> _reservations = [];
  List<Reservation> _filteredProductReservations = [];
  ReservationDetail? _selectedReservation;
  bool _isLoadingList = false;
  bool _isLoadingDetails = false;
  bool _isLoadingProductReservations = false;
  bool _isSubmitting = false; // For reservation submission/update status

  String? _listError;
  String? _detailError;
  String? _productReservationsError;
  String? _submissionError;

  // Price for the current reservation context
  num _currentReservationPrice = 0;

  // --- State needed for BasePaymentProvider implementation ---
  final TextEditingController _cashAmountController = TextEditingController();
  final List<CheckModel> _checks = [];
  final Map<dynamic, CheckModel> _selectedChecks = {};
  final List<PaymentEnum> _selectedPaymentMethods = [];
  ContactModel? _contact; // Contact associated with the reservation payment

  // --- Constructor ---
  ReservationProvider() {
    // Reservations typically involve receiving payment
    paymentDirection = PaymentDirection.receive;
    // Initialize other base provider state if needed
  }

  // --- Reservation Specific Getters ---
  List<Reservation> get reservations => _reservations;

  List<Reservation> get filteredProductReservations =>
      _filteredProductReservations;

  ReservationDetail? get selectedReservation => _selectedReservation;

  bool get isLoadingList => _isLoadingList;

  bool get isLoadingDetails => _isLoadingDetails;

  bool get isLoadingProductReservations => _isLoadingProductReservations;

  bool get isSubmitting => _isSubmitting;

  String? get listError => _listError;

  String? get detailError => _detailError;

  String? get productReservationsError => _productReservationsError;

  String? get submissionError => _submissionError;

  // --- BasePaymentProvider Overrides ---

  // Override isLoading to reflect reservation submission status
  @override
  bool get isLoading =>
      _isSubmitting; // Or combine with other loading states if needed

  // Override unpaidAmount to use the current reservation's price
  @override
  num get unpaidAmount => _currentReservationPrice;

  // NOTE: Removed overrides for selectedPaymentMethods, selectedChecks, contact (set via method),
  // cashAmountController, checks, availableChecks, paymentDirection (set in constructor),
  // getCashAmount, checksTotal, totalPaidAmount, paymentTotal, getUnpaidAmount, remainingAmount,
  // removeCheck, togglePaymentMethod. These are inherited from BasePaymentProvider.

  // --- Concrete implementations for BasePaymentProvider abstract getters ---
  @override
  TextEditingController get cashAmountController => _cashAmountController;

  @override
  List<CheckModel> get checks => _checks;

  @override
  Map<dynamic, CheckModel> get selectedChecks => _selectedChecks;

  @override
  List<PaymentEnum> get selectedPaymentMethods => _selectedPaymentMethods;

  @override
  ContactModel? get contact => _contact; // Return the local contact field

  // --- Public Methods ---

  /// Set the total price for the current reservation context (used for unpaidAmount).
  void setTotalPrice(num price) {
    // Renamed back from setCurrentReservationPrice
    _currentReservationPrice = price;
    notifyListeners(); // Notify if unpaidAmount depends on this
  }

  /// Set the contact associated with the current reservation.
  void setContact(ContactModel? newContact) {
    // Directly modify the inherited contact field if mutable, or handle differently
    // For now, assuming BasePaymentProvider's contact is settable or this manages its own.
    // If BasePaymentProvider.contact is final, this approach needs rethinking.
    // Let's assume we need a local variable for now if base.contact is not directly settable.
    _contact = newContact; // Set the local contact field
    // If using base provider's contact directly (and it's settable):
    // super.contact = newContact; // This won't work if base.contact is final getter
    // TODO: Clarify how contact is managed in BasePaymentProvider vs subclasses.
    // For now, let's assume we don't override/set contact here directly.
    // The contact might be passed during payment operations instead.
    notifyListeners();
  }

  // --- Reservation API Methods ---
  Future<void> fetchReservations() async {
    _isLoadingList = true;
    _listError = null;
    notifyListeners();

    try {
      final fetchedReservations = await _apiService.listReservations();
      _reservations = fetchedReservations;
    } catch (e) {
      _listError = e.toString();
      _reservations = [];
    } finally {
      _isLoadingList = false;
      notifyListeners();
    }
  }

  Future<void> fetchReservationDetails({required int reservationId}) async {
    _isLoadingDetails = true;
    _detailError = null;
    _selectedReservation = null;
    notifyListeners();

    try {
      _selectedReservation =
          await _apiService.getReservation(reservationId: reservationId);
      // Set price for payment context if needed
      setTotalPrice(
          _selectedReservation?.totalPrice ?? 0); // Use renamed method
      // Set contact if available
      setContact(_selectedReservation
          ?.contact); // Assuming contact is part of ReservationDetail
    } catch (e) {
      _detailError = e.toString();
    } finally {
      _isLoadingDetails = false;
      notifyListeners();
    }
  }

  Future<bool> addReservation({required Map<String, dynamic> data}) async {
    _isSubmitting = true;
    _submissionError = null;
    notifyListeners();

    try {
      // Use inherited totalPaidAmount and preparePaymentDetails
      if (paymentTotal > 0) {
        // Ensure preparePaymentDetails uses the correct direction (receive)
        data['payment_details'] = preparePaymentDetails();
      }

      await _apiService.createReservation(data: data);
      fetchReservations(); // Refresh list
      _resetPaymentState(); // Clear payment form state
      // contact should be managed appropriately, maybe cleared here if set per-reservation
      // setContact(null);

      _isSubmitting = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _submissionError =
          FailedResponseModel.fromJson(e.response!.data).message ?? 'حدث خطأ';
      _isSubmitting = false;
      notifyListeners();
      throw FailedResponseModel.fromJson(
          e.response!.data); // Re-throw for form handling
    } catch (e) {
      _submissionError = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> editReservation({
    required int reservationId,
    required Map<String, dynamic> data,
  }) async {
    _isSubmitting = true;
    _submissionError = null;
    notifyListeners();

    try {
      // Payment details might not be editable here, depends on API design
      // If payment can be added/modified during edit, include logic similar to addReservation
      // if (/* payment details changed */) {
      //   data['payment_details'] = preparePaymentDetails();
      // }

      final updatedReservation = await _apiService.updateReservation(
        reservationId: reservationId,
        data: data,
      );

      final index = _reservations.indexWhere((res) => res.id == reservationId);
      if (index != -1) {
        _reservations[index] = updatedReservation;
      }

      if (_selectedReservation?.id == reservationId) {
        // Refresh the details to get the latest state
        await fetchReservationDetails(reservationId: reservationId);
      }

      _isSubmitting = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _submissionError =
          FailedResponseModel.fromJson(e.response!.data).message ?? 'حدث خطأ';
      _isSubmitting = false;
      notifyListeners();
      throw FailedResponseModel.fromJson(
          e.response!.data); // Re-throw for form handling
    } catch (e) {
      _submissionError = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> changeReservationStatus({
    required int reservationId,
    required ReservationStatus status,
    String? changeReason,
  }) async {
    _isSubmitting = true;
    _submissionError = null;
    notifyListeners();

    try {
      // Payment details usually not relevant when changing status
      final updatedReservation = await _apiService.updateReservationStatus(
        reservationId: reservationId,
        status: status,
        changeReason: changeReason,
      );

      final index = _reservations.indexWhere((res) => res.id == reservationId);
      if (index != -1) {
        _reservations[index] = updatedReservation;
      }

      if (_selectedReservation?.id == reservationId) {
        // Refresh the details to get the latest state
        await fetchReservationDetails(reservationId: reservationId);
      }

      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _submissionError = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeReservation({required int reservationId}) async {
    _isSubmitting = true;
    _submissionError = null;
    notifyListeners();

    try {
      // Payment details not relevant for cancellation
      await _apiService.cancelReservation(reservationId: reservationId);
      _reservations.removeWhere((res) => res.id == reservationId);

      if (_selectedReservation?.id == reservationId) {
        _selectedReservation = null;
      }

      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _submissionError = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetches reservations for a specific product using the new specialized endpoint
  Future<void> fetchProductReservations({
    String? productId,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    _isLoadingProductReservations = true;
    _productReservationsError = null;
    notifyListeners();

    try {
      final fetchedReservations = await _apiService.getProductReservations(
        productId: productId,
        status: status,
        fromDate: fromDate,
        toDate: toDate,
      );
      _filteredProductReservations = fetchedReservations;
    } catch (e) {
      _productReservationsError = e.toString();
      _filteredProductReservations = [];
    } finally {
      _isLoadingProductReservations = false;
      notifyListeners();
    }
  }

  /// Clear any previously loaded product reservations
  void clearProductReservations() {
    _filteredProductReservations = [];
    _productReservationsError = null;
    notifyListeners();
  }

  // Reset payment state after successful operation using local fields via getters
  void _resetPaymentState() {
    cashAmountController.clear(); // Access via getter
    selectedPaymentMethods.clear(); // Access via getter
    selectedChecks.clear(); // Access via getter
    checks.clear(); // Access via getter
    setContact(null); // Clear the contact
    setTotalPrice(0); // Reset the price
    notifyListeners(); // Notify listeners after resetting state
  }

  // --- BasePaymentProvider Method Implementations ---
  // addPayment is abstract in BasePaymentProvider, but for Reservations,
  // payment is typically part of add/edit reservation.
  // If a separate payment screen exists for reservations, implement this.
  // Otherwise, provide a dummy implementation or adjust BasePaymentProvider.
  @override
  Future<bool> addPayment() async {
    // If payment is only handled within addReservation, this might not be needed.
    if (kDebugMode) {
      print("addPayment called on ReservationProvider - check if needed.");
    }
    // Example: If you could add a payment separately after reservation creation
    // String reservationId = _selectedReservation?.id.toString() ?? '';
    // if (reservationId.isEmpty) return false;
    // try {
    //   _isSubmitting = true; notifyListeners();
    //   await ApiClient.post('/api/v1/reservations/$reservationId/payments', {
    //     'paymentDetails': preparePaymentDetails(),
    //   });
    //   _resetPaymentState();
    //   fetchReservationDetails(reservationId: int.parse(reservationId)); // Refresh details
    //   _isSubmitting = false; notifyListeners();
    //   return true;
    // } catch (e) {
    //    // Handle error
    //   _isSubmitting = false; notifyListeners();
    //   return false;
    // }
    return false; // Return false if not implemented/used
  }

  // Validate payment details before adding/editing reservation
  @override
  bool validatePayment() {
    errorMessages = null; // Use inherited errorMessages

    // Use inherited totalPaidAmount and unpaidAmount (which uses _currentReservationPrice)
    if (paymentTotal <= 0) {
      errorMessages = 'يجب إدخال تفاصيل الدفعة.';
      notifyListeners();
      return false;
    }

    if (paymentTotal > unpaidAmount) {
      errorMessages = 'المبلغ المدفوع أكبر من قيمة الحجز.';
      notifyListeners();
      return false;
    }

    // Add specific checks if needed (e.g., selected check validity)

    return true;
  }

  // Dispose local controllers and inherited ones
  @override
  void dispose() {
    _cashAmountController.dispose(); // Dispose local controller
    super
        .dispose(); // Call super to dispose base class resources (like its cash controller if any)
  }
}
