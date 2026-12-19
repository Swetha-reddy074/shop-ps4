// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'formatters.dart';

/// Builds a clean WhatsApp receipt URL (no Meta API required).
String buildWhatsAppUrl(String message, {String? phone}) {
  final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  final encoded = Uri.encodeComponent(message);
  if (digits.length == 10) {
    return 'https://wa.me/91$digits?text=$encoded';
  }
  if (digits.length > 10) {
    return 'https://wa.me/$digits?text=$encoded';
  }
  return 'https://wa.me/?text=$encoded';
}

/// Formats an itemized customer receipt ready to share on WhatsApp.
String formatOrderReceipt({
  required String shopName,
  required ShopOrder order,
  required List<OrderItem> items,
}) {
  final lines = <String>[
    '*$shopName — Bill #${order.id ?? ''}*',
    'Customer: ${order.customerName}',
    'Payment: ${order.paymentMode.toUpperCase()}',
    '------------------------',
  ];
  for (final item in items) {
    lines.add(
      '• ${item.productName}: ${formatQty(item.quantity)} ${item.unit} × ${formatRupees(item.unitPrice)} = ${formatRupees(item.lineTotal)}',
    );
  }
  lines.add('------------------------');
  lines.add('*Total: ${formatRupees(order.totalAmount)}*');
  if (order.paymentMode == 'credit') {
    lines.add('Added to your udhaar khata.');
  } else {
    lines.add('Payment received. Thank you!');
  }
  return lines.join('\n');
}

/// Formats a ready-to-send supplier restock list for all low-stock items.
String formatSupplierReorder({
  required String shopName,
  required List<Product> lowStockProducts,
}) {
  final lines = <String>[
    'Namaste, please send stock for *$shopName*:',
    '',
  ];
  for (final p in lowStockProducts) {
    final targetQty = (p.lowStockThreshold * 2 - p.stockQty).ceil();
    final orderQty = targetQty < 5 ? 10 : targetQty;
    lines.add('• ${p.name} — $orderQty ${p.unit} (left: ${formatQty(p.stockQty)})');
  }
  lines.add('');
  lines.add('Please confirm availability & rate. Thank you!');
  return lines.join('\n');
}

/// Formats the nightly cash-register (*galla*) summary for WhatsApp/family sharing.
String formatDailyGallaSummary({
  required String shopName,
  required double cashTotal,
  required double upiTotal,
  required double creditTotal,
  required double totalReceivables,
  required int ordersCount,
  required int lowStockCount,
}) {
  final total = cashTotal + upiTotal + creditTotal;
  return [
    '*$shopName — Today\'s Hisaab*',
    'Total Sales: *${formatRupees(total)}* ($ordersCount orders)',
    '• Cash in galla: ${formatRupees(cashTotal)}',
    '• UPI received: ${formatRupees(upiTotal)}',
    '• Udhaar given: ${formatRupees(creditTotal)}',
    'Pending Udhaar to collect: ${formatRupees(totalReceivables)}',
    'Low stock items: $lowStockCount',
  ].join('\n');
}

/// Opens WhatsApp share link safely or copies text if launcher fails.
Future<void> shareOnWhatsApp(
  BuildContext context, {
  required String message,
  String? phone,
  String copiedLabel = 'Copied to clipboard — paste in WhatsApp!',
}) async {
  await Clipboard.setData(ClipboardData(text: message));
  final uri = Uri.parse(buildWhatsAppUrl(message, phone: phone));
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(launched ? 'Opening WhatsApp...' : copiedLabel),
      backgroundColor: ShopColors.primary,
    ),
  );
}
