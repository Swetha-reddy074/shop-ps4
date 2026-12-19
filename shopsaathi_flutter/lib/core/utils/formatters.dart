import 'package:intl/intl.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

final _inrWhole = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

final _inrPrecise = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

final _dateShort = DateFormat('d MMM');
final _dateTimeShort = DateFormat('d MMM, h:mm a');

/// Formats rupee amounts with Indian digit grouping (e.g. ₹1,25,000).
String formatRupees(double amount, {bool forceDecimals = false}) {
  final abs = amount.abs();
  final formatted = (forceDecimals || (abs % 1).abs() > 0.004)
      ? _inrPrecise.format(abs)
      : _inrWhole.format(abs);
  return amount < 0 ? '-$formatted' : formatted;
}

/// Formats stock or order quantities cleanly without noisy trailing zeros.
String formatQty(double qty) {
  if ((qty - qty.roundToDouble()).abs() < 0.001) {
    return qty.round().toString();
  }
  return qty.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

String formatShortDate(DateTime dt) => _dateShort.format(dt.toLocal());

String formatDateTime(DateTime dt) => _dateTimeShort.format(dt.toLocal());

String formatRelativeTime(DateTime dt) {
  final local = dt.toLocal();
  final diff = DateTime.now().difference(local);
  if (diff.isNegative || diff.inSeconds < 45) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatShortDate(local);
}

String humanizeError(Object error) {
  final raw = error.toString();
  if (raw.contains('SocketException') ||
      raw.contains('Failed host lookup') ||
      raw.contains('Connection refused') ||
      raw.contains('XMLHttpRequest')) {
    return 'Cannot reach the ShopSaathi server right now. Check your connection and retry.';
  }
  if (raw.contains('TimeoutException')) {
    return 'The request took too long. Please try again.';
  }
  final cleaned = raw
      .replaceFirst(RegExp(r'^Exception:\s*'), '')
      .replaceFirst(RegExp(r'^ServerpodClientException\([^)]*\):\s*'), '')
      .trim();
  if (cleaned.isEmpty) return 'Something went wrong. Please retry.';
  return cleaned;
}

bool isCustomerOverdue(Customer c) {
  if (c.balanceDue <= 0) return false;
  final daysSince = DateTime.now().difference(c.lastActivityAt).inDays;
  final nearLimit = c.creditLimit > 0 && c.balanceDue >= c.creditLimit * 0.8;
  return daysSince >= 7 || nearLimit;
}

String paymentModeLabel(String mode) {
  return switch (mode.toLowerCase()) {
    'credit' || 'udhaar' => 'Udhaar',
    'upi' => 'UPI',
    'cash' => 'Cash',
    _ => mode,
  };
}

String intentLabel(String intent) {
  return switch (intent) {
    'create_order' => 'Order',
    'restock' => 'Restock',
    'payment_received' => 'Payment',
    _ => 'Review',
  };
}

String orderStatusLabel(String status) {
  return switch (status.toLowerCase()) {
    'pending' => 'Pending',
    'packing' => 'Packing',
    'ready' => 'Ready',
    'completed' => 'Completed',
    'cancelled' => 'Cancelled',
    _ => status,
  };
}

String? nextOrderStatus(String status) {
  return switch (status.toLowerCase()) {
    'pending' => 'packing',
    'packing' => 'ready',
    'ready' => 'completed',
    _ => null,
  };
}

String? nextOrderActionLabel(String status) {
  return switch (status.toLowerCase()) {
    'pending' => 'Start Packing',
    'packing' => 'Mark Ready',
    'ready' => 'Complete Order',
    _ => null,
  };
}
