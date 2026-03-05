import 'package:fitwnata_app/core/components/custom_snackbar_widget.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/services/api_service.dart';
import '../models/plan_model.dart';

class SubscriptionService {
  final ApiService _apiService = ApiService.instance;

  /// Get all subscription plans
  Future<List<Plan>> getPlans() async {
    try {
      final response = await _apiService.get<List<Plan>>(
        ApiConstants.plans,
        fromJson: (json) {
          if (json is List) {
            List<Plan> plans = [];
            for (var item in json) {
              if (item is Map<String, dynamic>) {
                plans.add(Plan.fromJson(item));
              }
            }
            return plans;
          } else {
            throw Exception('Unexpected JSON structure in plans response data');
          }
        },
      );

      if (response.success && response.data != null) {
        return response.data!;
      } else {
        throw response.message;
      }
    } catch (e) {
      print('SubscriptionService.getPlans error: $e');
      rethrow;
    }
  }

  /// Get user's current subscription
  Future<Map<String, dynamic>> getCurrentSubscription() async {
    return {
      'has_subscription': false,
      'status': 'inactive',
      'subscription': null,
      'plan': null,
      'message': 'Stripe integration has been removed.',
    };
  }

  /// Subscribe to a plan
  Future<Map<String, dynamic>> subscribeToPlan(
    String planId,
    String paymentMethodId,
  ) async {
    final message =
        'Subscription payment is unavailable because Stripe integration has been removed.';
    MySnackBar(title: "Error", message: message, isError: true);
    return {'success': false, 'message': message};
  }

  /// Cancel subscription
  Future<Map<String, dynamic>> cancelSubscription() async {
    return {
      'success': false,
      'message':
          'Subscription cancellation is unavailable because Stripe integration has been removed.',
    };
  }

  /// Resume subscription
  Future<Map<String, dynamic>> resumeSubscription() async {
    return {
      'success': false,
      'message':
          'Subscription resume is unavailable because Stripe integration has been removed.',
    };
  }

  Future<Map<String, dynamic>> swapSubscriptionPlan(String newPlanId) async {
    return {
      'success': false,
      'message':
          'Plan swap is unavailable because Stripe integration has been removed.',
    };
  }

  /// Update payment method for subscription
  Future<Map<String, dynamic>> updatePaymentMethod(
    String paymentMethodId,
  ) async {
    return {
      'success': false,
      'message':
          'Payment method update is unavailable because Stripe integration has been removed.',
    };
  }
}
