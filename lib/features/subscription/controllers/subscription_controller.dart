import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/plan_model.dart';
import '../services/subscription_service.dart';

class SubscriptionController extends GetxController {
  final SubscriptionService _subscriptionService = SubscriptionService();

  final isLoading = false.obs;
  final plans = <Plan>[].obs;
  final selectedPlan = Rxn<Plan>();
  final currentSubscription = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    loadPlans();
    loadCurrentSubscription();
  }

  Future<void> loadPlans() async {
    try {
      isLoading.value = true;
      final result = await _subscriptionService.getPlans();
      plans.value = result;

      final premiumPlans = result
          .where((plan) => plan.type == 'premium')
          .toList();
      if (premiumPlans.isNotEmpty) {
        selectedPlan.value = premiumPlans.first;
      } else if (result.isNotEmpty) {
        selectedPlan.value = result.first;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load subscription plans: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCurrentSubscription() async {
    try {
      isLoading.value = true;
      final result = await _subscriptionService.getCurrentSubscription();
      currentSubscription.value = result;
    } finally {
      isLoading.value = false;
    }
  }

  void selectPlan(Plan plan) {
    selectedPlan.value = plan;
  }

  Future<bool> subscribeToPlan() async {
    Get.snackbar(
      'Unavailable',
      'Subscription card payment is disabled. Stripe integration has been removed.',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
    return false;
  }

  Future<bool> swapSubscriptionPlan() async {
    Get.snackbar(
      'Unavailable',
      'Plan swap is disabled. Stripe integration has been removed.',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
    return false;
  }

  Future<bool> cancelSubscription() async {
    Get.snackbar(
      'Unavailable',
      'Subscription cancellation is disabled. Stripe integration has been removed.',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
    return false;
  }

  Future<bool> resumeSubscription() async {
    Get.snackbar(
      'Unavailable',
      'Subscription resume is disabled. Stripe integration has been removed.',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
    return false;
  }

  Future<bool> updatePaymentMethod(String paymentMethodId) async {
    Get.snackbar(
      'Unavailable',
      'Payment method update is disabled. Stripe integration has been removed.',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
    return false;
  }
}
