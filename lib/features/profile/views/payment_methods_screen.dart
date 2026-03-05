import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/payment_controller.dart';
import '../models/payment_method_model.dart' as app;

const Color kPrimaryColor = Color(0xFF0D5D5D);
const Color kBackgroundColor = Color(0xFFF7F8F8);
const Color kTextColorPrimary = Color(0xFF1E232C);
const Color kTextColorSecondary = Color(0xFF838BA1);

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final PaymentController controller = Get.put(PaymentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kTextColorPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Payment Methods',
          style: TextStyle(
            color: kTextColorPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manage your payment methods',
                style: TextStyle(color: kTextColorSecondary, fontSize: 16),
              ),
              const SizedBox(height: 24),
              if (controller.paymentMethods.isEmpty)
                _buildBPayInfo()
              else
                _buildPaymentMethodsList(controller.paymentMethods),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildBPayInfo() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.payment, size: 60, color: kTextColorSecondary),
          const SizedBox(height: 20),
          const Text(
            'B-PAY Enabled',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: kTextColorPrimary,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'No saved card is needed. Use B-PAY directly during checkout.',
            style: TextStyle(fontSize: 16, color: kTextColorSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => controller.addPaymentMethod(),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text('How B-PAY Works'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsList(List<app.PaymentMethod> methods) {
    return Column(
      children: methods
          .map(
            (method) => Card(
              child: ListTile(
                leading: const Icon(Icons.credit_card),
                title: Text(method.displayName),
                subtitle: method.expirationDate != null
                    ? Text('Exp ${method.expirationDate}')
                    : null,
                trailing: method.isDefault
                    ? const Chip(label: Text('Default'))
                    : TextButton(
                        onPressed: () =>
                            controller.setDefaultPaymentMethod(method.id),
                        child: const Text('Set Default'),
                      ),
              ),
            ),
          )
          .toList(),
    );
  }
}
