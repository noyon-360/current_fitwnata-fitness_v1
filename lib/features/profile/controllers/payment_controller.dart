import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/payment_method_model.dart' as app;

class PaymentController extends GetxController {
  final isLoading = false.obs;
  final paymentMethods = <app.PaymentMethod>[].obs;
  final selectedPaymentMethod = Rxn<app.PaymentMethod>();

  @override
  void onInit() {
    super.onInit();
    loadPaymentMethods();
  }

  bool get hasPaymentMethods => paymentMethods.isNotEmpty;
  int get paymentMethodsCount => paymentMethods.length;

  Future<void> loadPaymentMethods() async {
    // Stripe card storage has been removed. B-PAY does not require saved cards.
    paymentMethods.clear();
    selectedPaymentMethod.value = null;
    isLoading.value = false;
  }

  Future<bool> addPaymentMethod() async {
    Get.snackbar(
      'B-PAY',
      'No saved card is required. Use B-PAY directly during checkout.',
      backgroundColor: Colors.blueGrey,
      colorText: Colors.white,
    );
    return true;
  }

  Future<bool> setDefaultPaymentMethod(String paymentMethodId) async {
    Get.snackbar(
      'B-PAY',
      'Saved card methods are disabled. Use B-PAY at checkout.',
      backgroundColor: Colors.blueGrey,
      colorText: Colors.white,
    );
    return false;
  }

  Future<bool> deletePaymentMethod(String paymentMethodId) async {
    Get.snackbar(
      'B-PAY',
      'Saved card methods are disabled. Use B-PAY at checkout.',
      backgroundColor: Colors.blueGrey,
      colorText: Colors.white,
    );
    return false;
  }

  void selectPaymentMethod(app.PaymentMethod method) {
    selectedPaymentMethod.value = method;
  }
}
