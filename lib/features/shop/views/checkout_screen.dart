import 'package:fitwnata_app/core/app_colors.dart';
import 'package:fitwnata_app/features/profile/controllers/profile_controller.dart';
import 'package:fitwnata_app/features/shop/controllers/shop_controller.dart';
import 'package:fitwnata_app/features/shop/models/cart_model.dart';
import 'package:fitwnata_app/features/shop/services/bpay_service.dart';
import 'package:fitwnata_app/services/payment_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> cartItems;

  const CheckoutScreen({Key? key, required this.cartItems}) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final PaymentService _paymentService = PaymentService.instance;
  final ShopController _shopController = Get.find();
  final ProfileController _profileController = Get.put(ProfileController());

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _countryCodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _bankilyPhoneController = TextEditingController();
  final _bpayPasscodeController = TextEditingController();

  bool _isLoading = false;
  late List<CartItem> _cartItems;

  @override
  void initState() {
    super.initState();
    _cartItems = List.from(widget.cartItems);
    _nameController.text = _profileController.user.value?.name ?? '';
    _emailController.text = _profileController.user.value?.email ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _countryCodeController.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    _bankilyPhoneController.dispose();
    _bpayPasscodeController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool obscureText = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.kTextColorSecondary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.kPrimaryColor,
            width: 2,
          ),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildOrderItem(CartItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.grey.withValues(alpha: 0.1), blurRadius: 5),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.kBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: item.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _NetworkImageWithDiagnostics(
                          imageUrl: item.imageUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.shopping_bag_outlined,
                        color: AppColors.kTextColorSecondary,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: AppColors.kTextColorPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MUR ${item.salePrice == 0.0 ? item.price.toStringAsFixed(2) : item.salePrice!.toStringAsFixed(2)} × ${item.quantity}',
                      style: const TextStyle(
                        color: AppColors.kTextColorSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'MUR ${item.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.kTextColorPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummaryRow(
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal
                  ? AppColors.kTextColorPrimary
                  : AppColors.kTextColorSecondary,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: AppColors.kTextColorPrimary,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  double get _subtotal =>
      _cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  double get _shipping => _subtotal > 50 ? 0.0 : 5.99;
  double get _total => _subtotal + _shipping;

  String _resolveBPayLanguage() {
    final code = (Get.locale?.languageCode ?? 'fr').toLowerCase();
    if (code.startsWith('ar')) return 'ar';
    if (code.startsWith('en')) return 'en';
    return 'fr';
  }

  Future<void> _processCheckout() async {
    try {
      final operationId = 'FIT_${DateTime.now().millisecondsSinceEpoch}';
      final bpayResult = await BPayService.instance.pay(
        clientPhone: _bankilyPhoneController.text.trim(),
        passcode: _bpayPasscodeController.text.trim(),
        amount: _total,
        language: _resolveBPayLanguage(),
        operationId: operationId,
      );

      if (!bpayResult.success) {
        Get.snackbar(
          'Payment Failed',
          bpayResult.message,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final bpayOperationId =
          (bpayResult.operationId?.trim().isNotEmpty ?? false)
          ? bpayResult.operationId!.trim()
          : operationId;
      final paymentResult = await _paymentService.processCheckoutPayment(
        shippingInfo: {
          'street': _addressController.text.trim(),
          'city': _cityController.text.trim(),
          'postal_code': _zipCodeController.text.trim(),
          'country': _countryCodeController.text.trim(),
        },
        paymentMethod: 'bpay',
        bpayOperationId: bpayOperationId,
        clientPhone: _bankilyPhoneController.text.trim(),
        passcode: _bpayPasscodeController.text.trim(),
        language: _resolveBPayLanguage(),
      );

      if (paymentResult.success == true) {
        final currentCartItems = _shopController.cartService.cart.value.items;
        final itemsToRemove = currentCartItems.where(
          (cartItem) => !_cartItems.any(
            (updatedItem) => updatedItem.productId == cartItem.productId,
          ),
        );

        for (final item in itemsToRemove) {
          _shopController.removeItemFromCart(item.productId);
        }

        Get.snackbar(
          'Success',
          'Order placed successfully! Go check your order details.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.offAll(
          () => OrderConfirmationScreen(
            orderId: paymentResult.data?.id?.toString() ?? 'Unknown',
            totalAmount: _total,
          ),
        );
        return;
      }

      Get.snackbar(
        'Payment Failed',
        paymentResult.message ?? 'Payment processing failed',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Checkout failed: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> handlePay() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await _processCheckout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.kBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.kTextColorPrimary,
          ),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: AppColors.kTextColorPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Shipping Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kTextColorPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _emailController,
                  label: 'Email Address',
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Please enter your email'
                      : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _addressController,
                  label: 'Address',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Please enter your address'
                      : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _cityController,
                        label: 'City',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Please enter your city'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _zipCodeController,
                        label: 'ZIP Code',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Please enter ZIP code'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _countryCodeController,
                  label: 'Country',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Please enter country'
                      : null,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Order Summary',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kTextColorPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      ..._cartItems.map(_buildOrderItem),
                      const Divider(height: 32),
                      _buildOrderSummaryRow(
                        'Total',
                        'MUR ${_total.toStringAsFixed(2)}',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'B-PAY Payment',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kTextColorPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Text(
                    'Open Bankily app, choose B-PAY, confirm amount, then enter your Bankily phone and B-PAY passcode below.',
                    style: TextStyle(color: AppColors.kTextColorSecondary),
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _bankilyPhoneController,
                  label: 'Bankily Phone Number',
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final phone = value?.trim() ?? '';
                    if (phone.isEmpty) return 'Please enter your Bankily phone';
                    if (!RegExp(r'^\d{8,15}$').hasMatch(phone)) {
                      return 'Invalid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _bpayPasscodeController,
                  label: 'B-PAY Passcode',
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  validator: (value) {
                    final pin = value?.trim() ?? '';
                    if (pin.isEmpty) {
                      return 'Please enter your B-PAY passcode';
                    }
                    if (!RegExp(r'^\d{4,8}$').hasMatch(pin)) {
                      return 'Invalid passcode';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _isLoading ? null : handlePay,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.kPrimaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  'Pay MUR ${_total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}

class _NetworkImageWithDiagnostics extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;

  const _NetworkImageWithDiagnostics({
    required this.imageUrl,
    this.width,
    this.height,
    this.fit,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const _PlaceholderImage();
    }

    return Image.network(
      imageUrl!,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image loading failed for URL: $imageUrl');
        debugPrint('Error: $error');
        return const _PlaceholderImage();
      },
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.shopping_bag_outlined,
        color: AppColors.kTextColorSecondary,
        size: 30,
      ),
    );
  }
}
