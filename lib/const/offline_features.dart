// lib/const/offline_features.dart

class OfflineFeatures {
  // Private constructor to prevent instantiation
  OfflineFeatures._();

  // Core offline functionality
  static const String offlineModeEnabled = "offline.mode.enabled";
  static const String offlineSync = "offline.sync";
  static const String offlineSyncView = "offline.sync.view";
  static const String offlineDataView = "offline.data.view";

  // Product offline features
  static const String offlineProductView = "offline.product.view";
  static const String offlineProductCreate = "offline.product.create";
  static const String offlineProductEdit = "offline.product.edit";
  static const String offlineProductDelete = "offline.product.delete";
  static const String offlineProductSearch = "offline.product.search";
  static const String offlineProductBarcodeScan =
      "offline.product.barcode.scan";

  // Order offline features
  static const String offlineOrderView = "offline.order.view";
  static const String offlineOrderCreate = "offline.order.create";
  static const String offlineOrderEdit = "offline.order.edit";
  static const String offlineOrderDelete = "offline.order.delete";
  static const String offlineOrderComplete = "offline.order.complete";

  // Customer offline features
  static const String offlineCustomerView = "offline.customer.view";
  static const String offlineCustomerCreate = "offline.customer.create";
  static const String offlineCustomerEdit = "offline.customer.edit";
  static const String offlineCustomerDelete = "offline.customer.delete";
  static const String offlineCustomerSearch = "offline.customer.search";

  // Vendor offline features
  static const String offlineVendorView = "offline.vendor.view";
  static const String offlineVendorCreate = "offline.vendor.create";
  static const String offlineVendorEdit = "offline.vendor.edit";
  static const String offlineVendorDelete = "offline.vendor.delete";
  static const String offlineVendorSearch = "offline.vendor.search";

  // Expense offline features
  static const String offlineExpenseView = "offline.expense.view";
  static const String offlineExpenseCreate = "offline.expense.create";
  static const String offlineExpenseEdit = "offline.expense.edit";
  static const String offlineExpenseDelete = "offline.expense.delete";

  // Payment offline features
  static const String offlinePaymentView = "offline.payment.view";
  static const String offlinePaymentCreate = "offline.payment.create";
  static const String offlinePaymentEdit = "offline.payment.edit";
  static const String offlinePaymentDelete = "offline.payment.delete";
  static const String offlinePaymentReceive = "offline.payment.receive";
  static const String offlinePaymentPay = "offline.payment.pay";

  // Check offline features
  static const String offlineCheckPayableView = "offline.check.payable.view";
  static const String offlineCheckPayableCreate =
      "offline.check.payable.create";
  static const String offlineCheckPayableEdit = "offline.check.payable.edit";
  static const String offlineCheckPayableDelete =
      "offline.check.payable.delete";
  static const String offlineCheckReceivableView =
      "offline.check.receivable.view";
  static const String offlineCheckReceivableCreate =
      "offline.check.receivable.create";
  static const String offlineCheckReceivableEdit =
      "offline.check.receivable.edit";
  static const String offlineCheckReceivableDelete =
      "offline.check.receivable.delete";

  // Purchase offline features
  static const String offlinePurchaseView = "offline.purchase.view";
  static const String offlinePurchaseCreate = "offline.purchase.create";
  static const String offlinePurchaseEdit = "offline.purchase.edit";
  static const String offlinePurchaseDelete = "offline.purchase.delete";

  // Product Reservation offline features
  static const String offlineProductReservationView =
      "offline.product_reservation.view";
  static const String offlineProductReservationCreate =
      "offline.product_reservation.create";
  static const String offlineProductReservationEdit =
      "offline.product_reservation.edit";
  static const String offlineProductReservationDelete =
      "offline.product_reservation.delete";
  static const String offlineProductReservationCancel =
      "offline.product_reservation.cancel";

  // Product Transformation offline features
  static const String offlineProductTransformationView =
      "offline.product_transformation.view";
  static const String offlineProductTransformationCreate =
      "offline.product_transformation.create";
  static const String offlineProductTransformationEdit =
      "offline.product_transformation.edit";
  static const String offlineProductTransformationDelete =
      "offline.product_transformation.delete";

  // Cash offline features
  static const String offlineCashView = "offline.cash.view";
  static const String offlineCashCreate = "offline.cash.create";

  // Warehouse offline features
  static const String offlineWarehouseView = "offline.warehouse.view";
  static const String offlineWarehouseStockUpdate =
      "offline.warehouse.stock.update";

  // Dashboard offline features
  static const String offlineDashboardView = "offline.dashboard.view";
  static const String offlineDashboardStats = "offline.dashboard.stats";

  // Reports offline features
  static const String offlineReportView = "offline.report.view";
  static const String offlineReportGenerate = "offline.report.generate";
  static const String offlineReportExport = "offline.report.export";

  // Helper method to get all offline features
  static List<String> getAllOfflineFeatures() {
    return [
      // Core offline functionality
      offlineModeEnabled,
      offlineSync,
      offlineSyncView,
      offlineDataView,

      // Product offline features
      offlineProductView,
      offlineProductCreate,
      offlineProductEdit,
      offlineProductDelete,
      offlineProductSearch,
      offlineProductBarcodeScan,

      // Order offline features
      offlineOrderView,
      offlineOrderCreate,
      offlineOrderEdit,
      offlineOrderDelete,
      offlineOrderComplete,

      // Customer offline features
      offlineCustomerView,
      offlineCustomerCreate,
      offlineCustomerEdit,
      offlineCustomerDelete,
      offlineCustomerSearch,

      // Vendor offline features
      offlineVendorView,
      offlineVendorCreate,
      offlineVendorEdit,
      offlineVendorDelete,
      offlineVendorSearch,

      // Expense offline features
      offlineExpenseView,
      offlineExpenseCreate,
      offlineExpenseEdit,
      offlineExpenseDelete,

      // Payment offline features
      offlinePaymentView,
      offlinePaymentCreate,
      offlinePaymentEdit,
      offlinePaymentDelete,
      offlinePaymentReceive,
      offlinePaymentPay,

      // Check offline features
      offlineCheckPayableView,
      offlineCheckPayableCreate,
      offlineCheckPayableEdit,
      offlineCheckPayableDelete,
      offlineCheckReceivableView,
      offlineCheckReceivableCreate,
      offlineCheckReceivableEdit,
      offlineCheckReceivableDelete,

      // Purchase offline features
      offlinePurchaseView,
      offlinePurchaseCreate,
      offlinePurchaseEdit,
      offlinePurchaseDelete,

      // Product Reservation offline features
      offlineProductReservationView,
      offlineProductReservationCreate,
      offlineProductReservationEdit,
      offlineProductReservationDelete,
      offlineProductReservationCancel,

      // Product Transformation offline features
      offlineProductTransformationView,
      offlineProductTransformationCreate,
      offlineProductTransformationEdit,
      offlineProductTransformationDelete,

      // Cash offline features
      offlineCashView,
      offlineCashCreate,

      // Warehouse offline features
      offlineWarehouseView,
      offlineWarehouseStockUpdate,

      // Dashboard offline features
      offlineDashboardView,
      offlineDashboardStats,

      // Reports offline features
      offlineReportView,
      offlineReportGenerate,
      offlineReportExport,
    ];
  }

  // Helper method to get offline features for a specific module
  static List<String> getOfflineFeaturesForModule(String module) {
    switch (module.toLowerCase()) {
      case 'product':
        return [
          offlineProductView,
          offlineProductCreate,
          offlineProductEdit,
          offlineProductDelete,
          offlineProductSearch,
          offlineProductBarcodeScan,
        ];
      case 'order':
        return [
          offlineOrderView,
          offlineOrderCreate,
          offlineOrderEdit,
          offlineOrderDelete,
          offlineOrderComplete,
        ];
      case 'customer':
        return [
          offlineCustomerView,
          offlineCustomerCreate,
          offlineCustomerEdit,
          offlineCustomerDelete,
          offlineCustomerSearch,
        ];
      case 'vendor':
        return [
          offlineVendorView,
          offlineVendorCreate,
          offlineVendorEdit,
          offlineVendorDelete,
          offlineVendorSearch,
        ];
      case 'expense':
        return [
          offlineExpenseView,
          offlineExpenseCreate,
          offlineExpenseEdit,
          offlineExpenseDelete,
        ];
      case 'payment':
        return [
          offlinePaymentView,
          offlinePaymentCreate,
          offlinePaymentEdit,
          offlinePaymentDelete,
          offlinePaymentReceive,
          offlinePaymentPay,
        ];
      case 'check':
        return [
          offlineCheckPayableView,
          offlineCheckPayableCreate,
          offlineCheckPayableEdit,
          offlineCheckPayableDelete,
          offlineCheckReceivableView,
          offlineCheckReceivableCreate,
          offlineCheckReceivableEdit,
          offlineCheckReceivableDelete,
        ];
      case 'purchase':
        return [
          offlinePurchaseView,
          offlinePurchaseCreate,
          offlinePurchaseEdit,
          offlinePurchaseDelete,
        ];
      case 'product_reservation':
        return [
          offlineProductReservationView,
          offlineProductReservationCreate,
          offlineProductReservationEdit,
          offlineProductReservationDelete,
          offlineProductReservationCancel,
        ];
      case 'product_transformation':
        return [
          offlineProductTransformationView,
          offlineProductTransformationCreate,
          offlineProductTransformationEdit,
          offlineProductTransformationDelete,
        ];
      case 'cash':
        return [
          offlineCashView,
          offlineCashCreate,
        ];
      case 'warehouse':
        return [
          offlineWarehouseView,
          offlineWarehouseStockUpdate,
        ];
      case 'dashboard':
        return [
          offlineDashboardView,
          offlineDashboardStats,
        ];
      case 'report':
        return [
          offlineReportView,
          offlineReportGenerate,
          offlineReportExport,
        ];
      default:
        return [];
    }
  }

  // Helper method to check if a feature is available offline
  static bool isFeatureAvailableOffline(String featureName) {
    return getAllOfflineFeatures().contains(featureName);
  }

  // Helper method to get offline feature for a specific online permission
  static String getOfflineFeatureForPermission(String permissionKey) {
    final permissionMap = {
      // Product permissions
      'screen.product.list': offlineProductView,
      'screen.product.details': offlineProductView,
      'action.product.create': offlineProductCreate,
      'action.product.edit': offlineProductEdit,
      'action.product.delete': offlineProductDelete,

      // Order permissions
      'screen.order.list': offlineOrderView,
      'screen.order.details': offlineOrderView,
      'action.order.create': offlineOrderCreate,
      'action.order.edit': offlineOrderEdit,
      'action.order.delete': offlineOrderDelete,

      // Customer permissions
      'screen.customer.list': offlineCustomerView,
      'screen.customer.details': offlineCustomerView,
      'action.customer.create': offlineCustomerCreate,
      'action.customer.edit': offlineCustomerEdit,
      'action.customer.delete': offlineCustomerDelete,

      // Vendor permissions
      'screen.vendor.list': offlineVendorView,
      'screen.vendor.details': offlineVendorView,
      'action.vendor.create': offlineVendorCreate,
      'action.vendor.edit': offlineVendorEdit,
      'action.vendor.delete': offlineVendorDelete,

      // Expense permissions
      'screen.expense.list': offlineExpenseView,
      'screen.expense.details': offlineExpenseView,
      'action.expense.create': offlineExpenseCreate,
      'action.expense.edit': offlineExpenseEdit,
      'action.expense.delete': offlineExpenseDelete,

      // Payment permissions
      'screen.payment.list': offlinePaymentView,
      'screen.payment.details': offlinePaymentView,
      'action.payment.create': offlinePaymentCreate,
      'action.payment.delete': offlinePaymentDelete,
      'action.payment.receive.create': offlinePaymentReceive,
      'action.payment.pay.create': offlinePaymentPay,

      // Check permissions
      'screen.check_payable.list': offlineCheckPayableView,
      'screen.check_payable.details': offlineCheckPayableView,
      'action.check_payable.create': offlineCheckPayableCreate,
      'action.check_payable.edit': offlineCheckPayableEdit,
      'action.check_payable.delete': offlineCheckPayableDelete,
      'screen.check_receivable.list': offlineCheckReceivableView,
      'screen.check_receivable.details': offlineCheckReceivableView,
      'action.check_receivable.create': offlineCheckReceivableCreate,
      'action.check_receivable.edit': offlineCheckReceivableEdit,
      'action.check_receivable.delete': offlineCheckReceivableDelete,

      // Purchase permissions
      'screen.purchase.list': offlinePurchaseView,
      'screen.purchase.details': offlinePurchaseView,
      'action.purchase.create': offlinePurchaseCreate,
      'action.purchase.edit': offlinePurchaseEdit,
      'action.purchase.delete': offlinePurchaseDelete,

      // Product Reservation permissions
      'screen.product_reservation.list': offlineProductReservationView,
      'screen.product_reservation.details': offlineProductReservationView,
      'action.product_reservation.create': offlineProductReservationCreate,
      'action.product_reservation.edit': offlineProductReservationEdit,
      'action.product_reservation.delete': offlineProductReservationDelete,
      'action.product_reservation.cancel': offlineProductReservationCancel,

      // Product Transformation permissions
      'screen.product_transformation.list': offlineProductTransformationView,
      'screen.product_transformation.details': offlineProductTransformationView,
      'action.product_transformation.create':
          offlineProductTransformationCreate,
      'action.product_transformation.edit': offlineProductTransformationEdit,
      'action.product_transformation.delete':
          offlineProductTransformationDelete,

      // Cash permissions
      'screen.cash.list': offlineCashView,
      'screen.cash.details': offlineCashView,
      'action.cash.create': offlineCashCreate,

      // Dashboard permissions
      'screen.dashboard.view': offlineDashboardView,

      // Warehouse permissions
      'screen.warehouse.view': offlineWarehouseView,
    };

    return permissionMap[permissionKey] ?? '';
  }
}
