// lib/const/app_permissions.dart

class AppPermissions {
  // Private constructor to prevent instantiation
  AppPermissions._();

  // Product Permissions
  static const String screenProductList = "screen.product.list";
  static const String screenProductDetails = "screen.product.details";
  static const String actionProductCreate = "action.product.create";
  static const String actionProductEdit = "action.product.edit";
  static const String actionProductDelete = "action.product.delete";
  static const String fieldProductPriceView = "field.product.price.view";
  static const String fieldProductCostView = "field.product.cost.view";
  static const String fieldProductQuantityView = "field.product.quantity.view";

  // Order Permissions
  static const String screenOrderList = "screen.order.list";
  static const String screenOrderDetails = "screen.order.details";
  static const String actionOrderCreate = "action.order.create";
  static const String actionOrderEdit = "action.order.edit";
  static const String actionOrderDelete = "action.order.delete";

  // Expense Permissions
  static const String screenExpenseList = "screen.expense.list";
  static const String screenExpenseDetails = "screen.expense.details";
  static const String actionExpenseCreate = "action.expense.create";
  static const String actionExpenseEdit = "action.expense.edit";
  static const String actionExpenseDelete = "action.expense.delete";

  // Product Reservation Permissions
  static const String screenProductReservationList =
      "screen.product_reservation.list";
  static const String screenProductReservationDetails =
      "screen.product_reservation.details";
  static const String actionProductReservationCreate =
      "action.product_reservation.create";
  static const String actionProductReservationEdit =
      "action.product_reservation.edit";
  static const String actionProductReservationDelete =
      "action.product_reservation.delete";
  static const String actionProductReservationCancel =
      "action.product_reservation.cancel";

  // Product Transformation Permissions
  static const String screenProductTransformationList =
      "screen.product_transformation.list";
  static const String screenProductTransformationDetails =
      "screen.product_transformation.details";
  static const String actionProductTransformationCreate =
      "action.product_transformation.create";
  static const String actionProductTransformationEdit =
      "action.product_transformation.edit";
  static const String actionProductTransformationDelete =
      "action.product_transformation.delete";

  // Cash Transaction Permissions
  static const String screenCashList = "screen.cash.list";
  static const String screenCashDetails = "screen.cash.details";
  static const String actionCashCreate = "action.cash.create";

  // Payment Permissions
  static const String screenPaymentList = "screen.payment.list";
  static const String screenPaymentDetails = "screen.payment.details";
  static const String actionPaymentCreate = "action.payment.create";
  static const String actionPaymentDelete = "action.payment.delete"; // New
  static const String actionPaymentReceiveCreate =
      "action.payment.receive.create"; // New
  static const String actionPaymentPayCreate =
      "action.payment.pay.create"; // New

  // Check Payable Permissions
  static const String screenCheckPayableList = "screen.check_payable.list";
  static const String screenCheckPayableDetails =
      "screen.check_payable.details";
  static const String actionCheckPayableCreate = "action.check_payable.create";
  static const String actionCheckPayableEdit = "action.check_payable.edit";
  static const String actionCheckPayableDelete = "action.check_payable.delete";

  // Check Receivable Permissions
  static const String screenCheckReceivableList =
      "screen.check_receivable.list";
  static const String screenCheckReceivableDetails =
      "screen.check_receivable.details";
  static const String actionCheckReceivableCreate =
      "action.check_receivable.create";
  static const String actionCheckReceivableEdit =
      "action.check_receivable.edit";
  static const String actionCheckReceivableDelete =
      "action.check_receivable.delete";

  // Purchase Permissions
  static const String screenPurchaseList = "screen.purchase.list";
  static const String screenPurchaseDetails = "screen.purchase.details";
  static const String actionPurchaseCreate = "action.purchase.create";
  static const String actionPurchaseEdit = "action.purchase.edit";
  static const String actionPurchaseDelete = "action.purchase.delete";

  // Customer Permissions
  static const String screenCustomerList = "screen.customer.list";
  static const String screenCustomerDetails = "screen.customer.details";
  static const String actionCustomerCreate = "action.customer.create";
  static const String actionCustomerEdit = "action.customer.edit";
  static const String actionCustomerDelete = "action.customer.delete";
  static const String screenCustomerOrders = "screen.customer.orders";

  // Vendor Permissions
  static const String screenVendorList = "screen.vendor.list";
  static const String screenVendorDetails = "screen.vendor.details";
  static const String actionVendorCreate = "action.vendor.create";
  static const String actionVendorEdit = "action.vendor.edit";
  static const String actionVendorDelete = "action.vendor.delete";

  // Return Permissions
  static const String screenReturnList = "screen.return.list";
  static const String screenReturnDetails = "screen.return.details";
  static const String actionReturnCreate = "action.return.create";
  static const String actionReturnEdit = "action.return.edit";
  static const String actionReturnDelete = "action.return.delete";
  static const String actionReturnCustomerCreate =
      "action.return.customer.create";
  static const String actionReturnSupplierCreate =
      "action.return.supplier.create";

  // New Screen Permissions
  static const String screenDashboardView = "screen.dashboard.view";
  static const String screenProductAttributesManagementView =
      "screen.product_attributes_management.view";
  static const String screenWarehouseView = "screen.warehouse.view";
  static const String screenProfitLossStatementView =
      "screen.profit_loss_statement.view";

  static const String screenUserList = "screen.user.list";
  static const String actionUserPermissionsEdit =
      "action.user.permissions.edit";

  static List<String> getAllPermissions() {
    return [
      // Product Permissions
      screenProductList,
      screenProductDetails,
      actionProductCreate,
      actionProductEdit,
      actionProductDelete,
      fieldProductPriceView,
      fieldProductCostView,
      fieldProductQuantityView,

      // Order Permissions
      screenOrderList,
      screenOrderDetails,
      actionOrderCreate,
      actionOrderEdit,
      actionOrderDelete,

      // Expense Permissions
      screenExpenseList,
      screenExpenseDetails,
      actionExpenseCreate,
      actionExpenseEdit,
      actionExpenseDelete,

      // Product Reservation Permissions
      screenProductReservationList,
      screenProductReservationDetails,
      actionProductReservationCreate,
      actionProductReservationEdit,
      actionProductReservationDelete,
      actionProductReservationCancel,

      // Product Transformation Permissions
      screenProductTransformationList,
      screenProductTransformationDetails,
      actionProductTransformationCreate,
      actionProductTransformationEdit,
      actionProductTransformationDelete,

      // Cash Transaction Permissions
      screenCashList,
      screenCashDetails,
      actionCashCreate,

      // Payment Permissions
      screenPaymentList,
      screenPaymentDetails,
      actionPaymentCreate,
      actionPaymentDelete, // New
      actionPaymentReceiveCreate, // New
      actionPaymentPayCreate, // New

      // Check Payable Permissions
      screenCheckPayableList,
      screenCheckPayableDetails,
      actionCheckPayableCreate,
      actionCheckPayableEdit,
      actionCheckPayableDelete,

      // Check Receivable Permissions
      screenCheckReceivableList,
      screenCheckReceivableDetails,
      actionCheckReceivableCreate,
      actionCheckReceivableEdit,
      actionCheckReceivableDelete,

      // Purchase Permissions
      screenPurchaseList,
      screenPurchaseDetails,
      actionPurchaseCreate,
      actionPurchaseEdit,
      actionPurchaseDelete,

      // Customer Permissions
      screenCustomerList,
      screenCustomerDetails,
      actionCustomerCreate,
      actionCustomerEdit,
      actionCustomerDelete,
      screenCustomerOrders,

      // Vendor Permissions
      screenVendorList,
      screenVendorDetails,
      actionVendorCreate,
      actionVendorEdit,
      actionVendorDelete,

      // Return Permissions
      screenReturnList,
      screenReturnDetails,
      actionReturnCreate,
      actionReturnEdit,
      actionReturnDelete,
      actionReturnCustomerCreate,
      actionReturnSupplierCreate,

      // New Screen Permissions
      screenDashboardView,
      screenProductAttributesManagementView,
      screenWarehouseView,
      screenProfitLossStatementView,

      // User Permissions
      screenUserList,
      actionUserPermissionsEdit,
    ];
  }
}
