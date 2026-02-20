import 'package:dio/dio.dart';
import 'package:mahaly/const/api_uris.dart';
import 'package:mahaly/const/payment_type.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/api_client.dart';

class ContactApiService {
  static Future<void> deleteContactPayment({
    required dynamic contactId,
    required dynamic paymentId,
    required PaymentType paymentType,
  }) async {
    try {
      await ApiClient.delete(
          ApiUris.deletePayment
              .replaceFirst(':contactId', contactId.toString())
              .replaceFirst(':paymentId', paymentId.toString()),
          data: {'type': paymentType.code});
    } on DioException catch (e) {
      ApiClient.logError(e, e.stackTrace);
      throw FailedResponseModel.fromJson(e.response!.data);
    } catch (e, stackTrace) {
      ApiClient.logError(e, stackTrace);
      throw FailedResponseModel(
        message: 'حدث خطأ غير متوقع',
        errors: {},
      );
    }
  }
}
