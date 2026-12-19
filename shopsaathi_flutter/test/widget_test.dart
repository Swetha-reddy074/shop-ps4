// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopsaathi/core/theme/app_theme.dart';
import 'package:shopsaathi/core/utils/formatters.dart';
import 'package:shopsaathi/core/widgets/status_widgets.dart';
import 'package:shopsaathi/models/draft_view_model.dart';
import 'package:shopsaathi_client/shopsaathi_client.dart';

void main() {
  group('Formatters', () {
    test('formats Indian rupee currency cleanly', () {
      expect(formatRupees(0), '₹0');
      expect(formatRupees(240), '₹240');
      expect(formatRupees(1250), '₹1,250');
      expect(formatRupees(125000), '₹1,25,000');
      expect(formatRupees(45.5), '₹45.50');
    });

    test('formats quantities without noisy trailing zeros', () {
      expect(formatQty(2.0), '2');
      expect(formatQty(0.5), '0.5');
      expect(formatQty(1.25), '1.25');
    });

    test('maps order statuses to next actions', () {
      expect(nextOrderStatus('pending'), 'packing');
      expect(nextOrderStatus('packing'), 'ready');
      expect(nextOrderStatus('ready'), 'completed');
      expect(nextOrderStatus('completed'), isNull);
    });
  });

  group('ParsedDraftData', () {
    test('parses verified draft items, warnings, and candidates safely', () {
      final draft = DraftAction(
        id: 1,
        shopId: 1,
        sourceType: 'whatsapp_paste',
        rawText: 'Ramesh bhai ke liye 2 atta udhaar',
        intentType: 'create_order',
        parsedJson:
            '{"intentType":"create_order","customerId":4,"customerName":"Ramesh","paymentMode":"credit","items":[{"rawName":"atta","quantity":2,"unit":"kg","matchedProductId":7,"matchedProductName":"Aashirvaad Atta 5kg","unitPrice":240,"matchScore":0.72,"matchStatus":"ambiguous","stockQty":1}],"candidatesByIndex":{"0":[{"id":7,"name":"Aashirvaad Atta 5kg","unit":"pack","price":240,"stockQty":1}]}}',
        warningsJson: '["Stock shortfall: requested 2, only 1 in stock"]',
        confidence: 0.72,
        parserUsed: 'deterministic_fallback',
        status: 'pending',
        createdAt: DateTime.now(),
      );

      final parsed = ParsedDraftData.fromDraft(draft);
      expect(parsed.intentType, 'create_order');
      expect(parsed.paymentMode, 'credit');
      expect(parsed.customerName, 'Ramesh');
      expect(parsed.items.length, 1);
      expect(parsed.items.first.candidates.length, 1);
      expect(parsed.items.first.matchStatus, 'ambiguous');
      expect(parsed.warnings.length, 1);
    });
  });

  group('Core UI widgets', () {
    testWidgets('renders StatusBadge, KpiCard, and LiveSyncPill', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ShopTheme.light(),
          home: Scaffold(
            body: Column(
              children: [
                StatusBadge.paymentMode('credit'),
                const LiveSyncPill(isConnected: true, pulseTick: 1),
                const KpiCard(
                  label: "Today's Sales",
                  value: '₹4,500',
                  icon: Icons.currency_rupee_rounded,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Udhaar'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text("Today's Sales"), findsOneWidget);
      expect(find.text('₹4,500'), findsOneWidget);
    });
  });
}
