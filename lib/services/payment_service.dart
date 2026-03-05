import 'package:fitwnata_app/features/shop/models/order_placed_model.dart';
import '../core/services/api_service.dart';
import '../core/constants/api_constants.dart';

class PaymentService {
  final ApiService _apiService = ApiService.instance;

  static PaymentService? _instance;
  static PaymentService get instance {
    _instance ??= PaymentService._internal();
    return _instance!;
  }

  PaymentService._internal();

  /// Process subscription payment
  Future<PaymentResult> processSubscriptionPayment({
    required String planId,
    required double amount,
    required String currency,
  }) async {
    return PaymentResult(
      success: false,
      error:
          'Stripe integration has been removed. Subscription card payments are disabled.',
    );
  }

  /// Process shop checkout payment
  Future<OrderPlacedModel> processCheckoutPayment({
    Map<String, dynamic>? shippingInfo,
    required String paymentMethod,
    String? bpayOperationId,
    String? clientPhone,
    String? passcode,
    String? language,
  }) async {
    try {
      final shipping = shippingInfo ?? <String, dynamic>{};
      final checkoutResponse = await _apiService.post<OrderPlacedData>(
        ApiConstants.shopCheckout,
        data: {
          'shipping_address': shipping,
          'payment_method': paymentMethod,
          if (bpayOperationId != null && bpayOperationId.trim().isNotEmpty)
            'bpay_operation_id': bpayOperationId.trim(),
          if (clientPhone != null && clientPhone.trim().isNotEmpty)
            'client_phone': clientPhone.trim(),
          if (passcode != null && passcode.trim().isNotEmpty)
            'passcode': passcode.trim(),
          if (language != null && language.trim().isNotEmpty)
            'language': language.trim(),
        },
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            print(
              'ShopService.processCheckoutPayment: Received JSON data: $json',
            );
            return OrderPlacedData.fromJson(json);
          } else {
            throw Exception(
              'Unexpected JSON structure in checkout response data',
            );
          }
        },
      );

      print("checkoutResponse.success => ${checkoutResponse.success}");
      print("checkoutResponse.message => ${checkoutResponse.message}");
      print("checkoutResponse.data => ${checkoutResponse.data}");

      if (!checkoutResponse.success) {
        final validationDetails = _flattenValidationErrors(
          checkoutResponse.errors,
        );
        final message = validationDetails.isEmpty
            ? checkoutResponse.message
            : '${checkoutResponse.message}: $validationDetails';

        return OrderPlacedModel(
          success: false,
          message: message,
          data: checkoutResponse.data,
        );
      }

      // Now map into your wrapper model
      return OrderPlacedModel(
        success: checkoutResponse.success,
        message: checkoutResponse.message,
        data: checkoutResponse.data,
      );
    } catch (e) {
      print("Checkout error: $e");
      return OrderPlacedModel(success: false, message: e.toString());
    }
  }

  String _flattenValidationErrors(Map<String, dynamic>? errors) {
    if (errors == null || errors.isEmpty) return '';

    final messages = <String>[];
    errors.forEach((field, value) {
      if (value is List) {
        for (final item in value) {
          if (item != null) {
            messages.add('$field ${item.toString()}');
          }
        }
      } else if (value != null) {
        messages.add('$field ${value.toString()}');
      }
    });

    return messages.join(' | ');
  }
}

/// Payment result model
class PaymentResult {
  final bool success;
  final String? error;
  final String? paymentIntentId;
  final String? orderId;

  PaymentResult({
    required this.success,
    this.error,
    this.paymentIntentId,
    this.orderId,
  });
}
