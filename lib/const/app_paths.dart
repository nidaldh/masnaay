class AppPaths {
  static const String update = '/update';
  static const String splash = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String createStore = '/create-store';
  static const String sales = '/sales';
  static const String multiPayment = '/multi-payment';
  static const String salesReport = '/sales-report';
  static const String purchaseReport = '/purchase-report';
  static const String order = '/order/:id';
  static const String editOrder = '/edit-order';
  static const String orderForm = '/order-form';
  static const String productsSalesReport = '/products-sales-report';
  static const String warehouse = '/warehouse';
  static const String customers = '/customers';
  static const String contacts = '/contacts';
  static const String contactsCustomers = '/contacts/customers';
  static const String contactsVendors = '/contacts/vendors';
  static const String expenses = '/expenses';
  static const String expenseAdd = '/expense/add';
  static const String expenseEdit = '/expense/edit';
  static const String contact = '/contact/:contactId';
  static const String contactForm = '/contact-form';
  static const String addPayment = '/add-payment';
  static const String vendorForm = '/vendor-form';
  static const String vendors = '/vendors';
  static const String vendorInfo = '/vendors/:vendorId';
  static const String purchaseForm = '/purchase/:vendorId';
  static const String vendorPurchase = '/vendor/:vendorId/purchase/:purchaseId';
  static const String receivableChecks = '/receivable-checks';
  static const String payableChecks = '/payable-checks';
  static const String dashboard = '/dashboard';
  static const String vendorPayments = '/vendor/:vendorId/payments';
  static const String expenseDetail = '/expense-detail/:id';
  static const String expensePayment = '/expense-payment';
  static const String resetPassword = '/reset-password';
  static const String productSalesReport = '/product/:productId/sales-report';
  static const String productHistory = '/product/:productId/history';
  static const String cash = '/cash';
  static const String createProductAttributes = '/create-product-attributes';
  static const String productForm = '/product-form';
  static const String incomeStatement = '/income-statement';
  static const String reservations = '/reservations';
  static const String productReservations = '/product-reservations';
  static const String transformations = '/transformations';
  static const String purchase = '/purchase';
  static const String returns = '/returns';
  static const String returnForm = '/return-form';
  static const String returnDetails = '/return/:returnId';
  static const String settings = '/settings';
  static const String accessDenied = '/access-denied';
  static const String featureDisabled = '/feature-disabled';
  static const String adminUserListForPermissions =
      '/admin/user-list-for-permissions';
  static const String adminEditUserPermissions =
      '/admin/edit-user-permissions/:userId';
  static const String visits = '/visits';
  static const String addVisit = '/add-visit';
  static const String storeStatus = '/store-status';
  static const String paymentMethods = '/payment-methods';
  static const String paymentMethodForm = '/payment-methods/form';

  static const List<String> publicRoutes = [
    login,
    resetPassword,
    update,
    splash,
    createStore,
  ];

  static const String productDetails = '/product/:productId';
}
