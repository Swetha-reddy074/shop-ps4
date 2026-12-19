import 'package:shopsaathi_server/src/generated/protocol.dart';
import 'package:shopsaathi_server/src/services/guardrail_verifier_service.dart';
import 'package:shopsaathi_server/src/services/order_extractor_service.dart';
import 'package:test/test.dart';

class _EvalCase {
  const _EvalCase({
    required this.id,
    required this.category,
    required this.input,
    required this.expectedIntent,
    this.expectedPaymentMode,
    this.expectedPaymentAmount,
    this.expectedCustomerNameContains,
    this.expectedItems = const [],
    this.expectNoItems = false,
    this.expectWarning = false,
    this.expectStockShortfallWarning = false,
    this.expectLowStockWarning = false,
    this.expectCreditLimitWarning = false,
    this.expectInvalidQtyWarning = false,
    this.expectAbsurdQtyWarning = false,
    this.expectDueDate = false,
  });

  final int id;
  final String category;
  final String input;
  final String expectedIntent;
  final String? expectedPaymentMode;
  final double? expectedPaymentAmount;
  final String? expectedCustomerNameContains;
  final List<({
    int? productId,
    double qty,
    String? unit,
    String? matchStatus,
  })> expectedItems;
  final bool expectNoItems;
  final bool expectWarning;
  final bool expectStockShortfallWarning;
  final bool expectLowStockWarning;
  final bool expectCreditLimitWarning;
  final bool expectInvalidQtyWarning;
  final bool expectAbsurdQtyWarning;
  final bool expectDueDate;
}

void main() {
  final now = DateTime.utc(2026, 12, 19);

  // Mirrors Sharma General Store demo catalog (plus a fuzzy lookalike pair).
  final products = <Product>[
    Product(
      id: 1,
      shopId: 1,
      name: 'Aashirvaad Atta 5kg',
      unit: 'bag',
      price: 265,
      stockQty: 14,
      lowStockThreshold: 5,
      aliasesCsv: 'atta,aashirvaad,gehu,flour,chakki atta',
      updatedAt: now,
    ),
    Product(
      id: 2,
      shopId: 1,
      name: 'Fortune Sunlite Oil 1L',
      unit: 'pouch',
      price: 155,
      stockQty: 3, // Low stock!
      lowStockThreshold: 6,
      aliasesCsv: 'oil,tel,fortune,sunlite,refined oil,cooking oil',
      updatedAt: now,
    ),
    Product(
      id: 3,
      shopId: 1,
      name: 'Tata Salt 1kg',
      unit: 'pack',
      price: 28,
      stockQty: 26,
      lowStockThreshold: 8,
      aliasesCsv: 'salt,namak,tata salt,iodized salt',
      updatedAt: now,
    ),
    Product(
      id: 4,
      shopId: 1,
      name: 'Amul Taaza Milk 1L',
      unit: 'pack',
      price: 66,
      stockQty: 2, // Low stock!
      lowStockThreshold: 6,
      aliasesCsv: 'milk,doodh,amul,taaza,dudh',
      updatedAt: now,
    ),
    Product(
      id: 5,
      shopId: 1,
      name: 'India Gate Basmati 5kg',
      unit: 'bag',
      price: 540,
      stockQty: 9,
      lowStockThreshold: 3,
      aliasesCsv: 'rice,chawal,basmati,india gate',
      updatedAt: now,
    ),
    Product(
      id: 6,
      shopId: 1,
      name: 'Toor Dal 1kg',
      unit: 'kg',
      price: 165,
      stockQty: 12,
      lowStockThreshold: 4,
      aliasesCsv: 'dal,toor,arhar,arhar dal,toor daal',
      updatedAt: now,
    ),
    Product(
      id: 7,
      shopId: 1,
      name: 'Moong Dal 1kg',
      unit: 'kg',
      price: 130,
      stockQty: 10,
      lowStockThreshold: 4,
      aliasesCsv: 'moong,moong dal,peeli dal,daal',
      updatedAt: now,
    ),
    Product(
      id: 8,
      shopId: 1,
      name: 'Sugar (Cheeni) 1kg',
      unit: 'kg',
      price: 46,
      stockQty: 22,
      lowStockThreshold: 8,
      aliasesCsv: 'sugar,cheeni,chini,shakkar',
      updatedAt: now,
    ),
    Product(
      id: 9,
      shopId: 1,
      name: 'Tata Tea Gold 500g',
      unit: 'pack',
      price: 310,
      stockQty: 11,
      lowStockThreshold: 4,
      aliasesCsv: 'tea,chai,chay,chai patti,tata tea',
      updatedAt: now,
    ),
    Product(
      id: 10,
      shopId: 1,
      name: 'Maggi 2-Minute Noodles',
      unit: 'pack',
      price: 14,
      stockQty: 45,
      lowStockThreshold: 12,
      aliasesCsv: 'maggi,noodles,maggie,2 minute',
      updatedAt: now,
    ),
    Product(
      id: 11,
      shopId: 1,
      name: 'Amul Butter 100g',
      unit: 'pack',
      price: 60,
      stockQty: 4, // Low stock!
      lowStockThreshold: 6,
      aliasesCsv: 'butter,makkhan,amul butter,makhhan',
      updatedAt: now,
    ),
  ];

  final customers = <Customer>[
    Customer(
      id: 1,
      shopId: 1,
      name: 'Ramesh Verma',
      phone: '9876543210',
      balanceDue: 1850,
      creditLimit: 2000,
      lastActivityAt: now.subtract(const Duration(days: 11)),
    ),
    Customer(
      id: 2,
      shopId: 1,
      name: 'Sunita Devi',
      phone: '9820112233',
      balanceDue: 1420,
      creditLimit: 3000,
      lastActivityAt: now.subtract(const Duration(days: 9)),
    ),
    Customer(
      id: 3,
      shopId: 1,
      name: 'Priya Nair',
      phone: '9898776655',
      balanceDue: 0,
      creditLimit: 2500,
      lastActivityAt: now.subtract(const Duration(days: 1)),
    ),
    Customer(
      id: 4,
      shopId: 1,
      name: 'Vikram Patel',
      phone: '9811223344',
      balanceDue: 2850,
      creditLimit: 3000,
      lastActivityAt: now.subtract(const Duration(days: 14)),
    ),
  ];

  final cases = <_EvalCase>[
    // 1. Clean single-item English order (cash default)
    const _EvalCase(
      id: 1,
      category: 'clean_single',
      input: '2 packs tata salt',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [(productId: 3, qty: 2, unit: 'pack', matchStatus: 'matched')],
    ),
    // 2. Clean multi-item Hinglish with customer & udhaar (triggers low-stock + credit limit)
    const _EvalCase(
      id: 2,
      category: 'multi_item_udhaar',
      input:
          'Ramesh bhai ke liye 2 Aashirvaad atta aur 1 Fortune oil udhaar mein likh do',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'credit',
      expectedCustomerNameContains: 'Ramesh',
      expectedItems: [
        (productId: 1, qty: 2, unit: null, matchStatus: 'matched'),
        (productId: 2, qty: 1, unit: null, matchStatus: 'matched'),
      ],
      expectWarning: true,
      expectLowStockWarning: true,
      expectCreditLimitWarning: true,
    ),
    // 3. Hinglish units: bori, kilo
    const _EvalCase(
      id: 3,
      category: 'hinglish_units',
      input: 'Priya ke liye 1 bori basmati aur 3 kilo cheeni',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedCustomerNameContains: 'Priya',
      expectedItems: [
        (productId: 5, qty: 1, unit: 'bori', matchStatus: 'matched'),
        (productId: 8, qty: 3, unit: 'kg', matchStatus: 'matched'),
      ],
    ),
    // 4. Hinglish unit: litre + UPI
    const _EvalCase(
      id: 4,
      category: 'hinglish_unit_upi',
      input: 'Sunita: 2 litre doodh gpay',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'upi',
      expectedCustomerNameContains: 'Sunita',
      expectedItems: [
        (productId: 4, qty: 2, unit: 'l', matchStatus: 'matched'),
      ],
      expectWarning: true,
      expectLowStockWarning: true,
    ),
    // 5. Devanagari digits (२, ५)
    const _EvalCase(
      id: 5,
      category: 'devanagari_digits',
      input: '२ pack maggi aur ५ kg toor dal',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 10, qty: 2, unit: 'pack', matchStatus: 'matched'),
        (productId: 6, qty: 5, unit: 'kg', matchStatus: 'matched'),
      ],
    ),
    // 6. Spelled Hindi numbers: do, teen
    const _EvalCase(
      id: 6,
      category: 'spelled_do_teen',
      input: 'do kilo sugar aur teen pack tata tea',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 8, qty: 2, unit: 'kg', matchStatus: 'matched'),
        (productId: 9, qty: 3, unit: 'pack', matchStatus: 'matched'),
      ],
    ),
    // 7. Spelled Hindi fractions: aadha, dedh
    const _EvalCase(
      id: 7,
      category: 'spelled_aadha_dedh',
      input: 'aadha kilo moong dal aur dedh kilo cheeni',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 7, qty: 0.5, unit: 'kg', matchStatus: 'matched'),
        (productId: 8, qty: 1.5, unit: 'kg', matchStatus: 'matched'),
      ],
    ),
    // 8. Spelled Hindi fraction: dhai
    const _EvalCase(
      id: 8,
      category: 'spelled_dhai',
      input: 'dhai kilo toor dal',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 6, qty: 2.5, unit: 'kg', matchStatus: 'matched'),
      ],
    ),
    // 9. Verb-safe "de do" vs quantity "do kilo"
    const _EvalCase(
      id: 9,
      category: 'verb_safe_do',
      input: 'do kilo atta de do',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 1, qty: 2, unit: 'kg', matchStatus: 'matched'),
      ],
    ),
    // 10. Verb-safe "bhej do" without numeric "do"
    const _EvalCase(
      id: 10,
      category: 'verb_safe_bhej_do',
      input: 'tata salt bhej do',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 3, qty: 1, unit: 'pack', matchStatus: 'matched'),
      ],
    ),
    // 11. Payment mode baaki + due date kal
    const _EvalCase(
      id: 11,
      category: 'baaki_due_date',
      input: 'Priya: 3 pack maggi baaki kal dega',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'credit',
      expectedCustomerNameContains: 'Priya',
      expectedItems: [
        (productId: 10, qty: 3, unit: 'pack', matchStatus: 'matched'),
      ],
      expectDueDate: true,
    ),
    // 12. Payment mode PhonePe (UPI)
    const _EvalCase(
      id: 12,
      category: 'upi_phonepe',
      input: '1 bag india gate basmati phonepe',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'upi',
      expectedItems: [
        (productId: 5, qty: 1, unit: 'bag', matchStatus: 'matched'),
      ],
    ),
    // 13. Explicit cash order
    const _EvalCase(
      id: 13,
      category: 'cash_explicit',
      input: '4 pack tata salt cash',
      expectedIntent: 'create_order',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 3, qty: 4, unit: 'pack', matchStatus: 'matched'),
      ],
    ),
    // 14. Restock intent
    const _EvalCase(
      id: 14,
      category: 'restock',
      input: 'stock aaya 20 pack amul taaza milk aur 15 pouch fortune oil',
      expectedIntent: 'restock',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 4, qty: 20, unit: 'pack', matchStatus: 'matched'),
        (productId: 2, qty: 15, unit: 'pouch', matchStatus: 'matched'),
      ],
    ),
    // 15. Restock intent via "maal aaya"
    const _EvalCase(
      id: 15,
      category: 'restock_maal_aaya',
      input: 'maal aaya 10 bag aashirvaad atta',
      expectedIntent: 'restock',
      expectedPaymentMode: 'cash',
      expectedItems: [
        (productId: 1, qty: 10, unit: 'bag', matchStatus: 'matched'),
      ],
    ),
    // 16. Payment received (Hinglish)
    const _EvalCase(
      id: 16,
      category: 'payment_received_hi',
      input: 'Sunita ji ne 500 rupaye jama kar diye',
      expectedIntent: 'payment_received',
      expectedPaymentAmount: 500,
      expectedCustomerNameContains: 'Sunita',
      expectNoItems: true,
    ),
    // 17. Payment received (English + UPI)
    const _EvalCase(
      id: 17,
      category: 'payment_received_en',
      input: 'received 1000 rs from Ramesh via UPI',
      expectedIntent: 'payment_received',
      expectedPaymentMode: 'upi',
      expectedPaymentAmount: 1000,
      expectedCustomerNameContains: 'Ramesh',
      expectNoItems: true,
    ),
    // 18. Adversarial: completely unknown product
    const _EvalCase(
      id: 18,
      category: 'adv_unknown_product',
      input: '2 packs xyzzy quantum widgets',
      expectedIntent: 'create_order',
      expectedItems: [
        (productId: null, qty: 2, unit: 'pack', matchStatus: 'unmatched'),
      ],
      expectWarning: true,
    ),
    // 19. Adversarial: fuzzy lookalike product (ambiguous / uncertain)
    const _EvalCase(
      id: 19,
      category: 'adv_fuzzy_lookalike',
      input: '2 pack tta slt',
      expectedIntent: 'create_order',
      expectedItems: [
        (productId: 3, qty: 2, unit: 'pack', matchStatus: 'ambiguous'),
      ],
      expectWarning: true,
    ),
    // 20. Adversarial: stock shortfall (only 2 Amul Milk in stock)
    const _EvalCase(
      id: 20,
      category: 'adv_stock_shortfall',
      input: '5 pack amul taaza milk',
      expectedIntent: 'create_order',
      expectedItems: [
        (productId: 4, qty: 5, unit: 'pack', matchStatus: 'matched'),
      ],
      expectWarning: true,
      expectStockShortfallWarning: true,
    ),
    // 21. Adversarial: low-stock crossing (Amul Butter stock 4, threshold 6 -> 3 left)
    const _EvalCase(
      id: 21,
      category: 'adv_low_stock_cross',
      input: '1 pack amul butter',
      expectedIntent: 'create_order',
      expectedItems: [
        (productId: 11, qty: 1, unit: 'pack', matchStatus: 'matched'),
      ],
      expectWarning: true,
      expectLowStockWarning: true,
    ),
    // 22. Adversarial: negative quantity
    const _EvalCase(
      id: 22,
      category: 'adv_negative_qty',
      input: '-3 pack tata salt',
      expectedIntent: 'create_order',
      expectedItems: [
        (productId: 3, qty: -3, unit: 'pack', matchStatus: 'matched'),
      ],
      expectWarning: true,
      expectInvalidQtyWarning: true,
    ),
    // 23. Adversarial: zero quantity
    const _EvalCase(
      id: 23,
      category: 'adv_zero_qty',
      input: '0 kg sugar',
      expectedIntent: 'create_order',
      expectedItems: [
        (productId: 8, qty: 0, unit: 'kg', matchStatus: 'matched'),
      ],
      expectWarning: true,
      expectInvalidQtyWarning: true,
    ),
    // 24. Adversarial: absurd quantity (>500)
    const _EvalCase(
      id: 24,
      category: 'adv_absurd_qty',
      input: '900 pack maggi',
      expectedIntent: 'create_order',
      expectedItems: [
        (productId: 10, qty: 900, unit: 'pack', matchStatus: 'matched'),
      ],
      expectWarning: true,
      expectAbsurdQtyWarning: true,
      expectStockShortfallWarning: true,
    ),
    // 25. Adversarial: empty / gibberish input
    const _EvalCase(
      id: 25,
      category: 'adv_empty_gibberish',
      input: '   hello haha ok   ',
      expectedIntent: 'unknown',
      expectNoItems: true,
      expectWarning: true,
    ),
  ];

  // Additional direct check for truly empty input & credit limit breach.
  test('empty string produces unknown intent with warning and no items', () {
    final extraction = OrderExtractorService.parseDeterministic('');
    final verification = GuardrailVerifierService.verify(
      extraction: extraction,
      products: products,
      customers: customers,
    );
    expect(extraction.intentType, 'unknown');
    expect(extraction.items, isEmpty);
    expect(verification.warnings, isNotEmpty);
    expect(verification.confidence, lessThan(0.30));
  });

  test('25-case Hinglish + English + Devanagari + adversarial eval suite', () {
    var intentCorrect = 0;
    var expectedItemsTotal = 0;
    var extractedItemsTotal = 0;
    var extractedItemsCorrect = 0;
    var matchClassTotal = 0;
    var matchClassCorrect = 0;
    var warningExpectedTotal = 0;
    var warningCaughtTotal = 0;
    var shortfallExpectedTotal = 0;
    var shortfallCaughtTotal = 0;
    var paymentModeChecked = 0;
    var paymentModeCorrect = 0;

    final failures = <String>[];

    for (final tc in cases) {
      final extraction = OrderExtractorService.parseDeterministic(tc.input);
      final verification = GuardrailVerifierService.verify(
        extraction: extraction,
        products: products,
        customers: customers,
      );

      final warningsText = verification.warnings.join(' | ').toLowerCase();

      if (extraction.intentType == tc.expectedIntent) {
        intentCorrect++;
      } else {
        failures.add(
          '[#${tc.id} ${tc.category}] intent expected=${tc.expectedIntent} got=${extraction.intentType} | input="${tc.input}"',
        );
      }

      if (tc.expectedPaymentMode != null) {
        paymentModeChecked++;
        if (extraction.paymentMode == tc.expectedPaymentMode) {
          paymentModeCorrect++;
        } else {
          failures.add(
            '[#${tc.id} ${tc.category}] paymentMode expected=${tc.expectedPaymentMode} got=${extraction.paymentMode}',
          );
        }
      }

      if (tc.expectedPaymentAmount != null) {
        if (extraction.paymentAmount != tc.expectedPaymentAmount) {
          failures.add(
            '[#${tc.id} ${tc.category}] paymentAmount expected=${tc.expectedPaymentAmount} got=${extraction.paymentAmount}',
          );
        }
      }

      if (tc.expectedCustomerNameContains != null) {
        final gotName =
            verification.matchedCustomerName ?? extraction.customerName ?? '';
        if (!gotName.toLowerCase().contains(
              tc.expectedCustomerNameContains!.toLowerCase(),
            )) {
          failures.add(
            '[#${tc.id} ${tc.category}] customer expected contains "${tc.expectedCustomerNameContains}" got "$gotName"',
          );
        }
      }

      if (tc.expectDueDate && extraction.dueDate == null) {
        failures.add('[#${tc.id} ${tc.category}] expected dueDate != null');
      }

      // Item extraction precision/recall + match classification accuracy
      extractedItemsTotal += verification.parsedItems.length;
      if (tc.expectNoItems) {
        if (verification.parsedItems.isNotEmpty) {
          failures.add(
            '[#${tc.id} ${tc.category}] expected 0 items, got ${verification.parsedItems.length}: ${verification.parsedItems.map((e) => e.rawName).toList()}',
          );
        }
      } else {
        expectedItemsTotal += tc.expectedItems.length;
        final usedIndices = <int>{};

        for (final exp in tc.expectedItems) {
          matchClassTotal++;
          final matchIdx = verification.parsedItems.indexWhere((got) {
            final idx = verification.parsedItems.indexOf(got);
            if (usedIndices.contains(idx)) return false;
            final qtyOk = (got.quantity - exp.qty).abs() < 0.001;
            final idOk = exp.productId == null
                ? got.matchStatus == 'unmatched'
                : got.matchedProductId == exp.productId;
            return qtyOk && idOk;
          });

          if (matchIdx != -1) {
            usedIndices.add(matchIdx);
            extractedItemsCorrect++;
            final got = verification.parsedItems[matchIdx];
            if (exp.matchStatus == null || got.matchStatus == exp.matchStatus) {
              matchClassCorrect++;
            } else {
              failures.add(
                '[#${tc.id} ${tc.category}] item "${got.rawName}" matchStatus expected=${exp.matchStatus} got=${got.matchStatus} (score=${got.matchScore})',
              );
            }
            if (exp.unit != null && got.unit != exp.unit) {
              failures.add(
                '[#${tc.id} ${tc.category}] item "${got.rawName}" unit expected=${exp.unit} got=${got.unit}',
              );
            }
          } else {
            // Check if matchStatus itself was wrong or item missed completely
            final gotSummary = verification.parsedItems
                .map(
                  (e) =>
                      '${e.rawName}(qty=${e.quantity},unit=${e.unit},pid=${e.matchedProductId},status=${e.matchStatus},score=${e.matchScore})',
                )
                .join(', ');
            failures.add(
              '[#${tc.id} ${tc.category}] expected item(pid=${exp.productId},qty=${exp.qty},unit=${exp.unit},status=${exp.matchStatus}) not found in [$gotSummary]',
            );
          }
        }
      }

      if (tc.expectWarning) {
        warningExpectedTotal++;
        final hasAllSpecificWarnings =
            (!tc.expectLowStockWarning || warningsText.contains('threshold')) &&
            (!tc.expectCreditLimitWarning ||
                warningsText.contains('credit limit')) &&
            (!tc.expectInvalidQtyWarning ||
                warningsText.contains('invalid quantity')) &&
            (!tc.expectAbsurdQtyWarning ||
                warningsText.contains('unusually large quantity'));
        if (verification.warnings.isNotEmpty && hasAllSpecificWarnings) {
          warningCaughtTotal++;
        } else {
          failures.add(
            '[#${tc.id} ${tc.category}] missing expected warning(s). got=${verification.warnings}',
          );
        }
      }

      if (tc.expectStockShortfallWarning) {
        shortfallExpectedTotal++;
        if (warningsText.contains('stock shortfall')) {
          shortfallCaughtTotal++;
        } else {
          failures.add(
            '[#${tc.id} ${tc.category}] missed stock shortfall warning. got=${verification.warnings}',
          );
        }
      }
    }

    final intentAcc = intentCorrect / cases.length;
    final paymentModeAcc = paymentModeChecked == 0
        ? 1.0
        : paymentModeCorrect / paymentModeChecked;
    final itemPrecision = extractedItemsTotal == 0
        ? 1.0
        : extractedItemsCorrect / extractedItemsTotal;
    final itemRecall = expectedItemsTotal == 0
        ? 1.0
        : extractedItemsCorrect / expectedItemsTotal;
    final matchClassAcc =
        matchClassTotal == 0 ? 1.0 : matchClassCorrect / matchClassTotal;
    final warningCatchRate = warningExpectedTotal == 0
        ? 1.0
        : warningCaughtTotal / warningExpectedTotal;
    final shortfallCatchRate = shortfallExpectedTotal == 0
        ? 1.0
        : shortfallCaughtTotal / shortfallExpectedTotal;

    String pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

    // ignore: avoid_print
    print('');
    // ignore: avoid_print
    print('============================================================');
    // ignore: avoid_print
    print('  ShopSaathi 25-Case Extractor & Guardrail Eval Summary');
    // ignore: avoid_print
    print('============================================================');
    // ignore: avoid_print
    print('  Total Cases:                  ${cases.length}');
    // ignore: avoid_print
    print(
      '  Intent Accuracy:              $intentCorrect/${cases.length} (${pct(intentAcc)})',
    );
    // ignore: avoid_print
    print(
      '  Payment Mode Accuracy:        $paymentModeCorrect/$paymentModeChecked (${pct(paymentModeAcc)})',
    );
    // ignore: avoid_print
    print(
      '  Item Extraction Precision:    $extractedItemsCorrect/$extractedItemsTotal (${pct(itemPrecision)})',
    );
    // ignore: avoid_print
    print(
      '  Item Extraction Recall:       $extractedItemsCorrect/$expectedItemsTotal (${pct(itemRecall)})',
    );
    // ignore: avoid_print
    print(
      '  Match Class Accuracy:         $matchClassCorrect/$matchClassTotal (${pct(matchClassAcc)})',
    );
    // ignore: avoid_print
    print(
      '  Guardrail Warning Catch Rate: $warningCaughtTotal/$warningExpectedTotal (${pct(warningCatchRate)})',
    );
    // ignore: avoid_print
    print(
      '  Stock Shortfall Catch Rate:   $shortfallCaughtTotal/$shortfallExpectedTotal (${pct(shortfallCatchRate)})',
    );
    // ignore: avoid_print
    print('============================================================');
    if (failures.isNotEmpty) {
      // ignore: avoid_print
      print('  Mismatches (${failures.length}):');
      for (final f in failures) {
        // ignore: avoid_print
        print('    - $f');
      }
      // ignore: avoid_print
      print('============================================================');
    }

    // Strict pass thresholds
    expect(intentAcc, greaterThanOrEqualTo(0.92), reason: 'Intent accuracy below 92%');
    expect(paymentModeAcc, greaterThanOrEqualTo(0.92), reason: 'Payment mode accuracy below 92%');
    expect(itemPrecision, greaterThanOrEqualTo(0.85), reason: 'Item precision below 85%');
    expect(itemRecall, greaterThanOrEqualTo(0.85), reason: 'Item recall below 85%');
    expect(matchClassAcc, greaterThanOrEqualTo(0.80), reason: 'Match classification accuracy below 80%');
    expect(warningCatchRate, equals(1.0), reason: 'Guardrail warning catch rate must be 100%');
    expect(shortfallCatchRate, equals(1.0), reason: 'Stock shortfall catch rate must be 100%');
  });

  test('credit limit breach guardrail triggers on large udhaar order', () {
    final extraction = OrderExtractorService.parseDeterministic(
      'Vikram ke liye 2 bag india gate basmati udhaar',
    );
    final verification = GuardrailVerifierService.verify(
      extraction: extraction,
      products: products,
      customers: customers,
    );
    expect(extraction.intentType, 'create_order');
    expect(extraction.paymentMode, 'credit');
    expect(verification.matchedCustomerId, 4);
    expect(
      verification.warnings.any((w) => w.toLowerCase().contains('credit limit')),
      isTrue,
    );
  });
}
