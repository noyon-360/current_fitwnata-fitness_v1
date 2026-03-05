/// Payment method model representing a user's saved payment method
String _asString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  return value.toString();
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

bool _asBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return fallback;
}

class PaymentMethod {
  final String id;
  final String type; // 'card', 'paypal', etc.
  final String? last4; // Last 4 digits of card
  final String? brand; // Card brand (Visa, Mastercard, etc.)
  final int? expMonth; // Expiration month
  final int? expYear; // Expiration year
  bool isDefault; // Whether this is the default payment method (not final so it can be updated)

  PaymentMethod({
    required this.id,
    required this.type,
    this.last4,
    this.brand,
    this.expMonth,
    this.expYear,
    required this.isDefault,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: _asString(json['id']),
      type: _asString(json['type']),
      last4: json['last4']?.toString(),
      brand: json['brand']?.toString(),
      expMonth: _asInt(json['exp_month']),
      expYear: _asInt(json['exp_year']),
      isDefault: _asBool(json['is_default']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'last4': last4,
      'brand': brand,
      'exp_month': expMonth,
      'exp_year': expYear,
      'is_default': isDefault,
    };
  }

  /// Get a display name for the payment method
  String get displayName {
    if (type == 'card' && brand != null && last4 != null) {
      return '$brand ending in $last4';
    } else if (type == 'card') {
      return 'Credit/Debit Card';
    } else {
      return type;
    }
  }

  /// Get expiration date as a formatted string
  String? get expirationDate {
    if (expMonth != null && expYear != null) {
      return '${expMonth.toString().padLeft(2, '0')}/${expYear.toString().substring(2)}';
    }
    return null;
  }
}
