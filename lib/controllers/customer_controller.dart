import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/models/customer_model.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/utils/xlsx_util.dart';

class CustomerController extends GetxController {
  final authController = Get.find<AuthController>();
  List<CustomerModel> customers = <CustomerModel>[];
  List<CustomerOrderModel> orders = <CustomerOrderModel>[];
  bool isLoading = false;
  bool isLoadingCustomer = false;
  OrderModel? selectedOrderDetails;

  @override
  void onInit() {
    fetchCustomers();
    super.onInit();
  }

  Future<void> addCustomer(CustomerModel customer) async {
    isLoading = true;
    update(['loading']);
    await authController.storeRef.collection('customers').add(customer.toMap());
    fetchCustomers();
    isLoading = false;
    update(['loading', 'customers_list']);
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    isLoading = true;
    update(['loading']);
    await authController.storeRef
        .collection('customers')
        .doc(customer.id)
        .update(customer.toMap());
    int index = customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      customers[index] = customer;
    }
    isLoading = false;
    update(['loading', 'customers_list']);
  }

  Future<void> deleteCustomer(String customerId) async {
    isLoading = true;
    update(['loading']);
    await authController.storeRef
        .collection('customers')
        .doc(customerId)
        .delete();
    customers.removeWhere((c) => c.id == customerId);
    isLoading = false;
    update(['loading', 'customers_list']);
  }

  Future<void> fetchCustomers() async {
    isLoading = true;
    update(['loading']);
    QuerySnapshot snapshot =
        await authController.storeRef.collection('customers').get();
    customers = snapshot.docs
        .map((doc) => CustomerModel.fromDocumentSnapshot(doc))
        .toList();
    isLoading = false;
    update(['loading', 'customers_list']);
    update(['selectedCustomer']);
  }

  Future<void> fetchOrders(String customerId) async {
    isLoadingCustomer = true;
    update(['orders_list']);
    CollectionReference collectionReference = authController.storeRef
        .collection('customers')
        .doc(customerId)
        .collection('orders');
    QuerySnapshot snapshot = await collectionReference.get();
    orders = snapshot.docs
        .map((doc) => CustomerOrderModel.fromDocumentSnapshot(doc))
        .toList();
    isLoadingCustomer = false;
    update(['orders_list']);
  }

  Future<void> fetchOrderDetails(String orderId) async {
    isLoadingCustomer = true;
    update(['order_details']);
    try {
      final doc =
          await authController.storeRef.collection('orders').doc(orderId).get();
      selectedOrderDetails = OrderModel.fromDocumentSnapshot(doc);
    } catch (e) {
      print(e);
      selectedOrderDetails = null;
    }
    isLoadingCustomer = false;
    update(['order_details']);
  }

  Future<void> addTransaction(
    String orderId,
    double amount,
    DateTime date,
    String customerId,
  ) async {
    isLoadingCustomer = true;
    update(['order_details']);
    try {
      date = DateTime(
        date.year,
        date.month,
        date.day,
        DateTime.now().hour,
        DateTime.now().second,
      );
      final transaction = {
        'paidAmount': amount,
        'date': Timestamp.fromDate(date),
      };
      await authController.storeRef.collection('orders').doc(orderId).update({
        'transactions': FieldValue.arrayUnion([transaction]),
        'paidAmount': FieldValue.increment(amount),
      });

      await authController.storeRef
          .collection('customers')
          .doc(customerId)
          .collection('orders')
          .doc(orderId)
          .update({'paidAmount': FieldValue.increment(amount)});
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء إضافة الدفعة.');
    } finally {
      isLoadingCustomer = false;
      update(['order_details']);
    }
    await fetchOrderDetails(orderId);
  }

  double getTotalUnpaidAmount() {
    double totalUnpaid = 0.0;

    for (var order in orders) {
      totalUnpaid += order.total - order.paidAmount;
    }
    return totalUnpaid;
  }

  double getTotalSales() {
    double totalSales = 0.0;

    for (var order in orders) {
      totalSales += order.total;
    }
    return totalSales;
  }

  Future<void> exportCustomerToExcel() async {
    XlsxUtil().exportCustomerToExcel(customers);
  }
}
