class ApiUris {
  // static const String baseUrl = 'https://mahali.khidmatna.com';
  static const String baseUrl = 'http://192.168.50.239:8000';
  // static const String baseUrl = 'http://192.168.1.7:8000';
  // static const String baseUrl = 'http://192.168.88.10:8000';

  static const String api = '/api/v1';
  static const String contact = '$api/contacts';
  static const String productTransformations = '$api/product-transformations';

  static const String deletePayment = '$contact/:contactId/payments/:paymentId';

  static const String sales = '$api/orders';
}
