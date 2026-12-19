import 'package:shopsaathi_server/src/generated/protocol.dart';
import 'package:shopsaathi_server/src/services/reminder_service.dart';
import 'package:test/test.dart';

void main() {
  Customer makeCustomer({
    int id = 1,
    String name = 'Ramesh Verma',
    String? phone = '9876543210',
    double balanceDue = 1850.0,
    double creditLimit = 2000.0,
  }) {
    return Customer(
      id: id,
      shopId: 1,
      name: name,
      phone: phone,
      balanceDue: balanceDue,
      creditLimit: creditLimit,
      lastActivityAt: DateTime.utc(2026, 12, 10, 10, 0),
    );
  }

  List<LedgerEntry> makeEntries() {
    return [
      LedgerEntry(
        id: 1,
        shopId: 1,
        customerId: 1,
        entryType: 'credit_sale',
        amount: 600,
        note: 'Old dal & oil udhaar',
        createdAt: DateTime.utc(2026, 12, 1, 8, 0),
      ),
      LedgerEntry(
        id: 2,
        shopId: 1,
        customerId: 1,
        entryType: 'credit_sale',
        amount: 1250,
        note: '2 bag Aashirvaad Atta & sugar',
        // 2026-12-12 20:00 UTC -> 2026-12-13 IST
        createdAt: DateTime.utc(2026, 12, 12, 20, 0),
      ),
      LedgerEntry(
        id: 3,
        shopId: 1,
        customerId: 1,
        entryType: 'payment',
        amount: -500,
        note: 'Partial UPI payment',
        // Newer than credit sale, should NOT replace latest credit note
        createdAt: DateTime.utc(2026, 12, 15, 10, 0),
      ),
    ];
  }

  const bannedAggressiveWords = <String>[
    'legal',
    'police',
    'court',
    'threat',
    'blacklist',
    'shame',
    'dhokha',
    'warning',
    'last chance',
    'consequences',
    'strict action',
    'penal',
    'cheat',
    'fraud',
    'defaulter',
    'dhamki',
    'urgent!!!',
  ];

  group('ReminderService.buildReminder tones & languages', () {
    for (final language in ['hinglish', 'en']) {
      for (final tone in ['friendly', 'polite', 'firm']) {
        test(
          'generates clean itemized message for tone=$tone language=$language',
          () {
            final draft = ReminderService.buildReminder(
              customer: makeCustomer(balanceDue: 125000.50),
              entries: makeEntries(),
              shopName: 'Sharma General Store',
              tone: tone,
              language: language,
            );

            expect(draft.customerId, 1);
            expect(draft.customerName, 'Ramesh Verma');
            expect(draft.tone, tone);
            expect(draft.language, language);
            expect(draft.balanceDue, 125000.50);

            // Includes Indian-grouped rupee amount, customer name, shop name
            expect(draft.message, contains('Ramesh Verma'));
            expect(draft.message, contains('Sharma General Store'));
            expect(draft.message, contains('₹1,25,000.50'));

            // Includes latest credit_sale note (IST date 13 Dec 2026), NOT older or payment note
            expect(draft.message, contains('2 bag Aashirvaad Atta & sugar'));
            expect(draft.message, contains('13 Dec 2026'));
            expect(draft.message, isNot(contains('Old dal & oil udhaar')));
            expect(draft.message, isNot(contains('Partial UPI payment')));

            // Zero aggressive spam language
            final lower = draft.message.toLowerCase();
            for (final word in bannedAggressiveWords) {
              expect(
                lower,
                isNot(contains(word)),
                reason: 'Aggressive word "$word" found in $tone/$language message',
              );
            }

            // Valid wa.me URL with properly encoded message
            expect(draft.whatsappUrl, isNotNull);
            expect(draft.whatsappUrl, startsWith('https://wa.me/919876543210?text='));
            final uri = Uri.parse(draft.whatsappUrl!);
            expect(uri.queryParameters['text'], equals(draft.message));
          },
        );
      }
    }

    test('omits last bill line when no credit_sale entries exist', () {
      final draft = ReminderService.buildReminder(
        customer: makeCustomer(balanceDue: 500),
        entries: [
          LedgerEntry(
            shopId: 1,
            customerId: 1,
            entryType: 'payment',
            amount: -200,
            note: 'Cash received',
            createdAt: DateTime.utc(2026, 12, 10),
          ),
        ],
        shopName: 'Sharma General Store',
        tone: 'polite',
        language: 'hinglish',
      );

      expect(draft.message, isNot(contains('Pichla bill:')));
      expect(draft.message, isNot(contains('Last credit entry:')));
      expect(draft.message, contains('₹500'));
    });

    test('falls back safely on unknown tone/language values', () {
      final draft = ReminderService.buildReminder(
        customer: makeCustomer(balanceDue: 750),
        entries: const [],
        shopName: 'Sharma General Store',
        tone: 'aggressive_unknown',
        language: 'klingon',
      );

      expect(draft.tone, 'polite');
      expect(draft.language, 'hinglish');
      expect(draft.message, contains('Namaste Ramesh Verma ji'));
    });

    test('clamps negative balance display to ₹0', () {
      final draft = ReminderService.buildReminder(
        customer: makeCustomer(balanceDue: -200),
        entries: const [],
        shopName: 'Sharma General Store',
        tone: 'friendly',
        language: 'en',
      );
      expect(draft.message, contains('₹0'));
      expect(draft.message, isNot(contains('-200')));
    });
  });

  group('ReminderService.buildWhatsAppUrl phone normalization & encoding', () {
    test('normalizes 10-digit Indian phone number by prefixing 91', () {
      final url = ReminderService.buildWhatsAppUrl('9876543210', 'Hello ji!');
      expect(url, equals('https://wa.me/919876543210?text=Hello%20ji!'));
    });

    test('normalizes +91 formatted phone with spaces and hyphens', () {
      final url = ReminderService.buildWhatsAppUrl('+91 98765-43210', 'Namaste');
      expect(url, equals('https://wa.me/919876543210?text=Namaste'));
    });

    test('keeps 12-digit 91-prefixed number intact', () {
      final url = ReminderService.buildWhatsAppUrl('919876543210', 'Test');
      expect(url, equals('https://wa.me/919876543210?text=Test'));
    });

    test('returns null for missing, empty, too short, or too long phone', () {
      expect(ReminderService.buildWhatsAppUrl(null, 'Hi'), isNull);
      expect(ReminderService.buildWhatsAppUrl('', 'Hi'), isNull);
      expect(ReminderService.buildWhatsAppUrl('   ', 'Hi'), isNull);
      expect(ReminderService.buildWhatsAppUrl('98765', 'Hi'), isNull);
      expect(ReminderService.buildWhatsAppUrl('not-a-phone', 'Hi'), isNull);
      expect(
        ReminderService.buildWhatsAppUrl('1234567890123456', 'Hi'),
        isNull,
      );
    });

    test('URL-encodes newlines, rupee symbol, ampersands, and unicode', () {
      const msg = 'Namaste ji!\nBalance: ₹1,850 & Oil + Atta\n- A&B Store';
      final url = ReminderService.buildWhatsAppUrl('9876543210', msg);
      expect(url, isNotNull);
      expect(url, isNot(contains('\n')));
      expect(url, isNot(contains('₹')));
      expect(url, contains('%0A'));
      expect(url, contains('%26'));
      expect(Uri.parse(url!).queryParameters['text'], equals(msg));
    });
  });
}
