class PaymentService {
  const PaymentService();

  String? validateCardholder(String value) {
    if (value.trim().isEmpty) return 'Cardholder name is required';
    if (value.trim().length < 3) return 'Enter the full cardholder name';
    return null;
  }

  String? validateCardNumber(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Card number is required';
    if (digits.length < 13 || digits.length > 19) {
      return 'Invalid card number';
    }
    if (!_passesLuhn(digits)) return 'Invalid card number';
    return null;
  }

  String? validateExpiry(String value) {
    final match = RegExp(r'^(\d{2})\/(\d{2})$').firstMatch(value.trim());
    if (match == null) return 'Invalid expiry date';

    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return 'Invalid expiry date';

    final now = DateTime.now();
    final cardDate = DateTime(year, month + 1, 0);
    if (cardDate.isBefore(DateTime(now.year, now.month, 1))) {
      return 'Card has expired';
    }
    return null;
  }

  String? validateCvv(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 3 || digits.length > 4) return 'Invalid CVV';
    return null;
  }

  Future<bool> completeDemoPurchase() async {
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    return true;
  }

  bool _passesLuhn(String digits) {
    var sum = 0;
    var alternate = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var digit = int.parse(digits[i]);
      if (alternate) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }
}
