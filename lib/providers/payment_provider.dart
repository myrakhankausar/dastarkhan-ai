import 'package:flutter/foundation.dart';

import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  PaymentProvider(this._paymentService);

  final PaymentService _paymentService;

  bool _isProcessing = false;
  bool _isSuccessful = false;

  bool get isProcessing => _isProcessing;
  bool get isSuccessful => _isSuccessful;

  String? validateCardholder(String value) =>
      _paymentService.validateCardholder(value);
  String? validateCardNumber(String value) =>
      _paymentService.validateCardNumber(value);
  String? validateExpiry(String value) => _paymentService.validateExpiry(value);
  String? validateCvv(String value) => _paymentService.validateCvv(value);

  Future<bool> submitDemoPayment() async {
    _isProcessing = true;
    _isSuccessful = false;
    notifyListeners();

    final success = await _paymentService.completeDemoPurchase();

    _isProcessing = false;
    _isSuccessful = success;
    notifyListeners();
    return success;
  }

  void reset() {
    _isProcessing = false;
    _isSuccessful = false;
    notifyListeners();
  }
}
