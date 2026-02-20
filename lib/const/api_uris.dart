class ApiUris {
  static const String baseUrl = 'https://mahali.khidmatna.com';
  // static const String baseUrl = 'http://192.168.3.75:8000';
  // static const String baseUrl = 'http://192.168.50.219:8000';
  // static const String baseUrl = 'http://192.168.100.190:8000';
  // static const String baseUrl = 'http://10.90.0.239:8000';
  // static const String baseUrl = 'http://192.168.3.75:8000';

  static const String api = '/api/v1';
  static const String contact = '$api/contacts';
  static const String productTransformations = '$api/product-transformations';
  static const String visits = '$api/visits';

  static const String deletePayment = '$contact/:contactId/payments/:paymentId';

  static const String sales = '$api/orders';
}

///enter barcdode from the scanner
