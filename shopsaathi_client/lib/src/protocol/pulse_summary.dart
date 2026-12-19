/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:shopsaathi_client/src/protocol/protocol.dart' as _ivwby4k9;
import 'customer.dart' as _id4xn1l3;
import 'product.dart' as _i8ctgxfn;

/// Action-first daily operational summary for Today's Pulse.
abstract class PulseSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PulseSummary._({
    required this.pendingDraftsCount,
    required this.pendingOrdersCount,
    required this.packingOrdersCount,
    required this.readyOrdersCount,
    required this.lowStockCount,
    required this.totalReceivables,
    required this.overdueCustomersCount,
    required this.todaySalesTotal,
    required this.todayOrdersCount,
    required this.lowStockProducts,
    required this.overdueCustomers,
  });

  factory PulseSummary({
    required int pendingDraftsCount,
    required int pendingOrdersCount,
    required int packingOrdersCount,
    required int readyOrdersCount,
    required int lowStockCount,
    required double totalReceivables,
    required int overdueCustomersCount,
    required double todaySalesTotal,
    required int todayOrdersCount,
    required List<_i8ctgxfn.Product> lowStockProducts,
    required List<_id4xn1l3.Customer> overdueCustomers,
  }) = _PulseSummaryImpl;

  factory PulseSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return PulseSummary(
      pendingDraftsCount: jsonSerialization['pendingDraftsCount'] as int,
      pendingOrdersCount: jsonSerialization['pendingOrdersCount'] as int,
      packingOrdersCount: jsonSerialization['packingOrdersCount'] as int,
      readyOrdersCount: jsonSerialization['readyOrdersCount'] as int,
      lowStockCount: jsonSerialization['lowStockCount'] as int,
      totalReceivables: (jsonSerialization['totalReceivables'] as num)
          .toDouble(),
      overdueCustomersCount: jsonSerialization['overdueCustomersCount'] as int,
      todaySalesTotal: (jsonSerialization['todaySalesTotal'] as num).toDouble(),
      todayOrdersCount: jsonSerialization['todayOrdersCount'] as int,
      lowStockProducts: _ivwby4k9.Protocol()
          .deserialize<List<_i8ctgxfn.Product>>(
            jsonSerialization['lowStockProducts'],
          ),
      overdueCustomers: _ivwby4k9.Protocol()
          .deserialize<List<_id4xn1l3.Customer>>(
            jsonSerialization['overdueCustomers'],
          ),
    );
  }

  int pendingDraftsCount;

  int pendingOrdersCount;

  int packingOrdersCount;

  int readyOrdersCount;

  int lowStockCount;

  double totalReceivables;

  int overdueCustomersCount;

  double todaySalesTotal;

  int todayOrdersCount;

  List<_i8ctgxfn.Product> lowStockProducts;

  List<_id4xn1l3.Customer> overdueCustomers;

  /// Returns a shallow copy of this [PulseSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PulseSummary copyWith({
    int? pendingDraftsCount,
    int? pendingOrdersCount,
    int? packingOrdersCount,
    int? readyOrdersCount,
    int? lowStockCount,
    double? totalReceivables,
    int? overdueCustomersCount,
    double? todaySalesTotal,
    int? todayOrdersCount,
    List<_i8ctgxfn.Product>? lowStockProducts,
    List<_id4xn1l3.Customer>? overdueCustomers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PulseSummary',
      'pendingDraftsCount': pendingDraftsCount,
      'pendingOrdersCount': pendingOrdersCount,
      'packingOrdersCount': packingOrdersCount,
      'readyOrdersCount': readyOrdersCount,
      'lowStockCount': lowStockCount,
      'totalReceivables': totalReceivables,
      'overdueCustomersCount': overdueCustomersCount,
      'todaySalesTotal': todaySalesTotal,
      'todayOrdersCount': todayOrdersCount,
      'lowStockProducts': lowStockProducts.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'overdueCustomers': overdueCustomers.toJson(
        valueToJson: (v) => v.toJson(),
      ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PulseSummary',
      'pendingDraftsCount': pendingDraftsCount,
      'pendingOrdersCount': pendingOrdersCount,
      'packingOrdersCount': packingOrdersCount,
      'readyOrdersCount': readyOrdersCount,
      'lowStockCount': lowStockCount,
      'totalReceivables': totalReceivables,
      'overdueCustomersCount': overdueCustomersCount,
      'todaySalesTotal': todaySalesTotal,
      'todayOrdersCount': todayOrdersCount,
      'lowStockProducts': lowStockProducts.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'overdueCustomers': overdueCustomers.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PulseSummaryImpl extends PulseSummary {
  _PulseSummaryImpl({
    required int pendingDraftsCount,
    required int pendingOrdersCount,
    required int packingOrdersCount,
    required int readyOrdersCount,
    required int lowStockCount,
    required double totalReceivables,
    required int overdueCustomersCount,
    required double todaySalesTotal,
    required int todayOrdersCount,
    required List<_i8ctgxfn.Product> lowStockProducts,
    required List<_id4xn1l3.Customer> overdueCustomers,
  }) : super._(
         pendingDraftsCount: pendingDraftsCount,
         pendingOrdersCount: pendingOrdersCount,
         packingOrdersCount: packingOrdersCount,
         readyOrdersCount: readyOrdersCount,
         lowStockCount: lowStockCount,
         totalReceivables: totalReceivables,
         overdueCustomersCount: overdueCustomersCount,
         todaySalesTotal: todaySalesTotal,
         todayOrdersCount: todayOrdersCount,
         lowStockProducts: lowStockProducts,
         overdueCustomers: overdueCustomers,
       );

  /// Returns a shallow copy of this [PulseSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PulseSummary copyWith({
    int? pendingDraftsCount,
    int? pendingOrdersCount,
    int? packingOrdersCount,
    int? readyOrdersCount,
    int? lowStockCount,
    double? totalReceivables,
    int? overdueCustomersCount,
    double? todaySalesTotal,
    int? todayOrdersCount,
    List<_i8ctgxfn.Product>? lowStockProducts,
    List<_id4xn1l3.Customer>? overdueCustomers,
  }) {
    return PulseSummary(
      pendingDraftsCount: pendingDraftsCount ?? this.pendingDraftsCount,
      pendingOrdersCount: pendingOrdersCount ?? this.pendingOrdersCount,
      packingOrdersCount: packingOrdersCount ?? this.packingOrdersCount,
      readyOrdersCount: readyOrdersCount ?? this.readyOrdersCount,
      lowStockCount: lowStockCount ?? this.lowStockCount,
      totalReceivables: totalReceivables ?? this.totalReceivables,
      overdueCustomersCount:
          overdueCustomersCount ?? this.overdueCustomersCount,
      todaySalesTotal: todaySalesTotal ?? this.todaySalesTotal,
      todayOrdersCount: todayOrdersCount ?? this.todayOrdersCount,
      lowStockProducts:
          lowStockProducts ??
          this.lowStockProducts.map((e0) => e0.copyWith()).toList(),
      overdueCustomers:
          overdueCustomers ??
          this.overdueCustomers.map((e0) => e0.copyWith()).toList(),
    );
  }
}
