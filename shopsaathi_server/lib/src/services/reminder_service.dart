import '../generated/protocol.dart';

/// Generates polite, relationship-safe WhatsApp follow-up reminders for
/// customer udhaar balances, along with `wa.me` deep links.
class ReminderService {
  const ReminderService._();

  static const Set<String> validTones = {'friendly', 'polite', 'firm'};
  static const Set<String> validLanguages = {'hinglish', 'en'};

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Builds a [ReminderDraft] tailored to [tone] (`friendly`, `polite`, `firm`)
  /// and [language] (`hinglish`, `en`).
  static ReminderDraft buildReminder({
    required Customer customer,
    required List<LedgerEntry> entries,
    required String shopName,
    String tone = 'polite',
    String language = 'hinglish',
  }) {
    final normalizedTone = validTones.contains(tone.trim().toLowerCase())
        ? tone.trim().toLowerCase()
        : 'polite';
    final normalizedLang = validLanguages.contains(language.trim().toLowerCase())
        ? language.trim().toLowerCase()
        : 'hinglish';

    final amountStr = _formatRupees(customer.balanceDue);
    final lastCredit = _findLatestCreditEntry(entries);
    final lastCreditNote = lastCredit == null
        ? null
        : '${lastCredit.note.trim()} (${_formatDate(lastCredit.createdAt)})';

    final message = normalizedLang == 'en'
        ? _buildEnglishMessage(
            customerName: customer.name,
            amountStr: amountStr,
            shopName: shopName,
            tone: normalizedTone,
            lastCreditNote: lastCreditNote,
          )
        : _buildHinglishMessage(
            customerName: customer.name,
            amountStr: amountStr,
            shopName: shopName,
            tone: normalizedTone,
            lastCreditNote: lastCreditNote,
          );

    return ReminderDraft(
      customerId: customer.id ?? 0,
      customerName: customer.name,
      phone: customer.phone,
      balanceDue: customer.balanceDue,
      tone: normalizedTone,
      language: normalizedLang,
      message: message,
      whatsappUrl: buildWhatsAppUrl(customer.phone, message),
    );
  }

  /// Normalizes [rawPhone] into a `https://wa.me/<digits>?text=...` URL, or
  /// returns `null` when no valid 10+ digit phone number is available.
  static String? buildWhatsAppUrl(String? rawPhone, String message) {
    if (rawPhone == null) return null;
    var digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 15) return null;
    if (digits.length == 10) {
      digits = '91$digits';
    }
    final encoded = Uri.encodeComponent(message);
    return 'https://wa.me/$digits?text=$encoded';
  }

  static LedgerEntry? _findLatestCreditEntry(List<LedgerEntry> entries) {
    LedgerEntry? latest;
    for (final entry in entries) {
      if (entry.entryType == 'credit_sale' && entry.amount > 0) {
        if (latest == null || entry.createdAt.isAfter(latest.createdAt)) {
          latest = entry;
        }
      }
    }
    return latest;
  }

  static String _buildHinglishMessage({
    required String customerName,
    required String amountStr,
    required String shopName,
    required String tone,
    required String? lastCreditNote,
  }) {
    final detailLine = lastCreditNote == null
        ? ''
        : '\nPichla bill: $lastCreditNote';

    switch (tone) {
      case 'friendly':
        return 'Namaste $customerName ji,\n'
            'Aapka khata balance abhi ₹$amountStr hai.$detailLine\n'
            'Jab bhi suvidha ho, UPI ya dukaan par aakar jama kar dijiyega. Bahut dhanyavaad!\n'
            '- $shopName';
      case 'firm':
        return 'Namaste $customerName ji,\n'
            'Aapke khate mein ₹$amountStr pichle kuch samay se pending hain.$detailLine\n'
            'Kripya aane wale 1-2 din mein payment clear kar dijiyega taaki aage ka samaan aasaani se bheja ja sake.\n'
            'Dhanyavaad,\n'
            '- $shopName';
      case 'polite':
      default:
        return 'Namaste $customerName ji,\n'
            'Aasha hai aap sab theek honge. Chhota sa reminder tha — aapka ₹$amountStr ka udhaar balance pending hai.$detailLine\n'
            'Jab mauka mile, kripya ₹$amountStr bhej dijiyega ya dukaan par jama kar dijiyega. Agar payment ho chuka ho to kripya is message ko ignore karein.\n'
            'Dhanyavaad,\n'
            '- $shopName';
    }
  }

  static String _buildEnglishMessage({
    required String customerName,
    required String amountStr,
    required String shopName,
    required String tone,
    required String? lastCreditNote,
  }) {
    final detailLine = lastCreditNote == null
        ? ''
        : '\nLast credit entry: $lastCreditNote';

    switch (tone) {
      case 'friendly':
        return 'Hello $customerName,\n'
            'Just a quick note that your account balance is currently ₹$amountStr.$detailLine\n'
            'Feel free to clear it via UPI or at the store whenever convenient. Thank you for shopping with us!\n'
            '- $shopName';
      case 'firm':
        return 'Hello $customerName,\n'
            'This is a reminder that ₹$amountStr is currently overdue on your store account.$detailLine\n'
            'Please arrange the payment within the next 1-2 days so we can continue processing your credit orders smoothly.\n'
            'Thank you,\n'
            '- $shopName';
      case 'polite':
      default:
        return 'Hello $customerName,\n'
            'Hope you are doing well. A gentle reminder that your store balance of ₹$amountStr is pending.$detailLine\n'
            'Kindly settle ₹$amountStr whenever convenient via UPI or at the counter. If you have already paid, please disregard this message.\n'
            'Warm regards,\n'
            '- $shopName';
    }
  }

  static String _formatRupees(double value) {
    final clean = value < 0 ? 0.0 : (value * 100).roundToDouble() / 100;
    final hasDecimals = (clean - clean.roundToDouble()).abs() > 0.009;
    final parts = hasDecimals
        ? clean.toStringAsFixed(2).split('.')
        : [clean.toInt().toString()];
    final intPart = _groupIndianDigits(parts[0]);
    return parts.length == 2 ? '$intPart.${parts[1]}' : intPart;
  }

  static String _groupIndianDigits(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buf = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      buf.write(rest[i]);
      final remaining = rest.length - i - 1;
      if (remaining > 0 && remaining % 2 == 0) {
        buf.write(',');
      }
    }
    buf.write(',');
    buf.write(lastThree);
    return buf.toString();
  }

  static String _formatDate(DateTime dt) {
    final ist = dt.toUtc().add(const Duration(hours: 5, minutes: 30));
    final month = _months[ist.month - 1];
    return '${ist.day} $month ${ist.year}';
  }
}
