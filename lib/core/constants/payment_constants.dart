import 'package:flutter_dotenv/flutter_dotenv.dart';

class PaymentConstants {
  static String get bpayBaseUrl =>
      dotenv.env['BPAY_BASE_URL'] ?? 'https://ebankily-tst.appspot.com';
  static String get bpayClientId => dotenv.env['BPAY_CLIENT_ID'] ?? 'ebankily';
  static String get bpayUsername => dotenv.env['BPAY_USERNAME'] ?? 'ETS_EWE';
  static String get bpayPassword => dotenv.env['BPAY_PASSWORD'] ?? '12345';

  static const String defaultCurrency = 'MUR';
}
