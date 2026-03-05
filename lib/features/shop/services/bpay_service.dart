import 'dart:async';
import 'dart:convert';

import 'package:fitwnata_app/core/constants/payment_constants.dart';
import 'package:http/http.dart' as http;

class BPayService {
  static BPayService? _instance;
  static BPayService get instance => _instance ??= BPayService._internal();

  BPayService._internal();

  Future<BPayPaymentResult> pay({
    required String clientPhone,
    required String passcode,
    required double amount,
    required String language,
    required String operationId,
  }) async {
    try {
      final auth = await _authenticate();
      if (!auth.success || auth.accessToken == null) {
        return BPayPaymentResult(success: false, message: auth.message);
      }

      final payload = {
        'clientPhone': clientPhone,
        'passcode': passcode,
        'amount': amount.toStringAsFixed(2),
        'language': language.toLowerCase(),
        'operationId': operationId,
      };

      final response = await http
          .post(
            Uri.parse('${PaymentConstants.bpayBaseUrl}/payment'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer ${auth.accessToken}',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 30));

      final body = _safeDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final errorCode = (body['errorCode'] ?? '').toString();
        final message =
            (body['errorMessage'] ?? 'B-PAY payment response received')
                .toString();

        if (errorCode == '0') {
          return BPayPaymentResult(
            success: true,
            message: message,
            transactionId: body['transactionId']?.toString(),
            operationId: operationId,
          );
        }

        return BPayPaymentResult(
          success: false,
          message: message,
          operationId: operationId,
          transactionId: body['transactionId']?.toString(),
        );
      }

      return BPayPaymentResult(
        success: false,
        message:
            body['errorMessage']?.toString() ??
            'B-PAY payment failed (${response.statusCode})',
        operationId: operationId,
      );
    } on TimeoutException {
      return _checkTransactionAfterTimeout(operationId: operationId);
    } catch (e) {
      return BPayPaymentResult(
        success: false,
        message: 'B-PAY error: $e',
        operationId: operationId,
      );
    }
  }

  Future<BPayAuthResult> _authenticate() async {
    try {
      final response = await http
          .post(
            Uri.parse('${PaymentConstants.bpayBaseUrl}/authentification'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {
              'grant_type': 'password',
              'username': PaymentConstants.bpayUsername,
              'password': PaymentConstants.bpayPassword,
              'client_id': PaymentConstants.bpayClientId,
            },
          )
          .timeout(const Duration(seconds: 20));

      final body = _safeDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final token = body['access_token']?.toString();
        if (token != null && token.isNotEmpty) {
          return BPayAuthResult(
            success: true,
            accessToken: token,
            message: 'Token received',
          );
        }
      }

      return BPayAuthResult(
        success: false,
        message:
            body['error_description']?.toString() ??
            body['error']?.toString() ??
            'B-PAY authentication failed',
      );
    } on TimeoutException {
      return BPayAuthResult(
        success: false,
        message: 'B-PAY authentication timeout',
      );
    } catch (e) {
      return BPayAuthResult(
        success: false,
        message: 'B-PAY authentication error: $e',
      );
    }
  }

  Future<BPayPaymentResult> _checkTransactionAfterTimeout({
    required String operationId,
  }) async {
    final auth = await _authenticate();
    if (!auth.success || auth.accessToken == null) {
      return BPayPaymentResult(
        success: false,
        message:
            'Payment timed out and transaction check failed during authentication.',
        operationId: operationId,
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('${PaymentConstants.bpayBaseUrl}/checkTransaction'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${auth.accessToken}',
            },
            body: jsonEncode({'operationId': operationId}),
          )
          .timeout(const Duration(seconds: 20));

      final body = _safeDecode(response.body);
      final status = (body['status'] ?? body['transactionStatus'] ?? '')
          .toString()
          .toUpperCase();
      final transactionId = body['transactionId']?.toString();

      if (status == 'TS') {
        return BPayPaymentResult(
          success: true,
          message: 'Payment succeeded after timeout verification.',
          operationId: operationId,
          transactionId: transactionId,
        );
      }

      if (status == 'TF') {
        return BPayPaymentResult(
          success: false,
          message: 'Payment failed after timeout verification.',
          operationId: operationId,
          transactionId: transactionId,
        );
      }

      if (status == 'TA') {
        return BPayPaymentResult(
          success: false,
          message:
              'Payment status is ambiguous. Please verify transaction manually.',
          operationId: operationId,
          transactionId: transactionId,
        );
      }

      return BPayPaymentResult(
        success: false,
        message: 'Payment timeout. Transaction status could not be confirmed.',
        operationId: operationId,
        transactionId: transactionId,
      );
    } catch (_) {
      return BPayPaymentResult(
        success: false,
        message: 'Payment timeout and check transaction also timed out.',
        operationId: operationId,
      );
    }
  }

  Map<String, dynamic> _safeDecode(String body) {
    if (body.trim().isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}

class BPayAuthResult {
  final bool success;
  final String message;
  final String? accessToken;

  BPayAuthResult({
    required this.success,
    required this.message,
    this.accessToken,
  });
}

class BPayPaymentResult {
  final bool success;
  final String message;
  final String? transactionId;
  final String? operationId;

  BPayPaymentResult({
    required this.success,
    required this.message,
    this.transactionId,
    this.operationId,
  });
}
