class ApiUris {
  // const String baseUrl  = 'http://mahali.khidmatna.com';
// const String baseUrl  = 'http://192.168.50.190:8000';
  static const String baseUrl = 'http://192.168.50.162:8000';

  static const String api = '/api/v1';
  static const String contact = '$api/contacts';

  static const String deletePayment = '$contact/:contactId/payments/:paymentId';
}
