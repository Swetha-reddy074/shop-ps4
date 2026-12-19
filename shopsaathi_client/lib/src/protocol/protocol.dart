/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:shopsaathi_client/src/protocol/activity_log.dart' as _i0fsr9c2;
import 'package:shopsaathi_client/src/protocol/customer.dart' as _i64qxa41;
import 'package:shopsaathi_client/src/protocol/draft_action.dart' as _i0z7h8rl;
import 'package:shopsaathi_client/src/protocol/ledger_entry.dart' as _i53davng;
import 'package:shopsaathi_client/src/protocol/order_item.dart' as _iawxb2tj;
import 'package:shopsaathi_client/src/protocol/product.dart' as _invkcfhi;
import 'package:shopsaathi_client/src/protocol/shop_order.dart' as _ijdnlzng;
import 'activity_log.dart' as _ipk33df5;
import 'customer.dart' as _id4xn1l3;
import 'draft_action.dart' as _i33fbxa4;
import 'draft_commit_input.dart' as _ih3nhl5s;
import 'draft_commit_item.dart' as _i006nhlw;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'ledger_entry.dart' as _ivha9tke;
import 'order_item.dart' as _imuez7sb;
import 'parsed_draft_item.dart' as _iyuvqmcl;
import 'product.dart' as _i8ctgxfn;
import 'pulse_summary.dart' as _ie3xb0o3;
import 'reminder_draft.dart' as _ikw8tplm;
import 'shop.dart' as _isgf2ncs;
import 'shop_order.dart' as _iokhesfk;
import 'sync_event.dart' as _imn3m1ht;
export 'activity_log.dart';
export 'customer.dart';
export 'draft_action.dart';
export 'draft_commit_input.dart';
export 'draft_commit_item.dart';
export 'greetings/greeting.dart';
export 'ledger_entry.dart';
export 'order_item.dart';
export 'parsed_draft_item.dart';
export 'product.dart';
export 'pulse_summary.dart';
export 'reminder_draft.dart';
export 'shop.dart';
export 'shop_order.dart';
export 'sync_event.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ipk33df5.ActivityLog>,
          _isc.getType<_id4xn1l3.Customer>,
          _isc.getType<_i33fbxa4.DraftAction>,
          _isc.getType<_ih3nhl5s.DraftCommitInput>,
          _isc.getType<_i006nhlw.DraftCommitItem>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ivha9tke.LedgerEntry>,
          _isc.getType<_imuez7sb.OrderItem>,
          _isc.getType<_iyuvqmcl.ParsedDraftItem>,
          _isc.getType<_i8ctgxfn.Product>,
          _isc.getType<_ie3xb0o3.PulseSummary>,
          _isc.getType<_ikw8tplm.ReminderDraft>,
          _isc.getType<_isgf2ncs.Shop>,
          _isc.getType<_iokhesfk.ShopOrder>,
          _isc.getType<_imn3m1ht.SyncEvent>,
          _isc.getType<_ipk33df5.ActivityLog?>,
          _isc.getType<_id4xn1l3.Customer?>,
          _isc.getType<_i33fbxa4.DraftAction?>,
          _isc.getType<_ih3nhl5s.DraftCommitInput?>,
          _isc.getType<_i006nhlw.DraftCommitItem?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ivha9tke.LedgerEntry?>,
          _isc.getType<_imuez7sb.OrderItem?>,
          _isc.getType<_iyuvqmcl.ParsedDraftItem?>,
          _isc.getType<_i8ctgxfn.Product?>,
          _isc.getType<_ie3xb0o3.PulseSummary?>,
          _isc.getType<_ikw8tplm.ReminderDraft?>,
          _isc.getType<_isgf2ncs.Shop?>,
          _isc.getType<_iokhesfk.ShopOrder?>,
          _isc.getType<_imn3m1ht.SyncEvent?>,
          _isc.getType<List<_i006nhlw.DraftCommitItem>>,
          _isc.getType<List<_i8ctgxfn.Product>>,
          _isc.getType<List<_id4xn1l3.Customer>>,
          _isc.getType<List<_i0z7h8rl.DraftAction>>,
          _isc.getType<List<_invkcfhi.Product>>,
          _isc.getType<List<_i64qxa41.Customer>>,
          _isc.getType<List<_i53davng.LedgerEntry>>,
          _isc.getType<List<_ijdnlzng.ShopOrder>>,
          _isc.getType<List<_iawxb2tj.OrderItem>>,
          _isc.getType<List<_i0fsr9c2.ActivityLog>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'ActivityLog',
          'Customer',
          'DraftAction',
          'DraftCommitInput',
          'DraftCommitItem',
          'Greeting',
          'LedgerEntry',
          'OrderItem',
          'ParsedDraftItem',
          'Product',
          'PulseSummary',
          'ReminderDraft',
          'Shop',
          'ShopOrder',
          'SyncEvent',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ipk33df5.ActivityLog) {
      return _ipk33df5.ActivityLog.fromJson(data) as T;
    }
    if (t == _id4xn1l3.Customer) {
      return _id4xn1l3.Customer.fromJson(data) as T;
    }
    if (t == _i33fbxa4.DraftAction) {
      return _i33fbxa4.DraftAction.fromJson(data) as T;
    }
    if (t == _ih3nhl5s.DraftCommitInput) {
      return _ih3nhl5s.DraftCommitInput.fromJson(data) as T;
    }
    if (t == _i006nhlw.DraftCommitItem) {
      return _i006nhlw.DraftCommitItem.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ivha9tke.LedgerEntry) {
      return _ivha9tke.LedgerEntry.fromJson(data) as T;
    }
    if (t == _imuez7sb.OrderItem) {
      return _imuez7sb.OrderItem.fromJson(data) as T;
    }
    if (t == _iyuvqmcl.ParsedDraftItem) {
      return _iyuvqmcl.ParsedDraftItem.fromJson(data) as T;
    }
    if (t == _i8ctgxfn.Product) {
      return _i8ctgxfn.Product.fromJson(data) as T;
    }
    if (t == _ie3xb0o3.PulseSummary) {
      return _ie3xb0o3.PulseSummary.fromJson(data) as T;
    }
    if (t == _ikw8tplm.ReminderDraft) {
      return _ikw8tplm.ReminderDraft.fromJson(data) as T;
    }
    if (t == _isgf2ncs.Shop) {
      return _isgf2ncs.Shop.fromJson(data) as T;
    }
    if (t == _iokhesfk.ShopOrder) {
      return _iokhesfk.ShopOrder.fromJson(data) as T;
    }
    if (t == _imn3m1ht.SyncEvent) {
      return _imn3m1ht.SyncEvent.fromJson(data) as T;
    }
    if (t == _isc.getType<_ipk33df5.ActivityLog?>()) {
      return (data != null ? _ipk33df5.ActivityLog.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_id4xn1l3.Customer?>()) {
      return (data != null ? _id4xn1l3.Customer.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i33fbxa4.DraftAction?>()) {
      return (data != null ? _i33fbxa4.DraftAction.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ih3nhl5s.DraftCommitInput?>()) {
      return (data != null ? _ih3nhl5s.DraftCommitInput.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i006nhlw.DraftCommitItem?>()) {
      return (data != null ? _i006nhlw.DraftCommitItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivha9tke.LedgerEntry?>()) {
      return (data != null ? _ivha9tke.LedgerEntry.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imuez7sb.OrderItem?>()) {
      return (data != null ? _imuez7sb.OrderItem.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyuvqmcl.ParsedDraftItem?>()) {
      return (data != null ? _iyuvqmcl.ParsedDraftItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8ctgxfn.Product?>()) {
      return (data != null ? _i8ctgxfn.Product.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ie3xb0o3.PulseSummary?>()) {
      return (data != null ? _ie3xb0o3.PulseSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikw8tplm.ReminderDraft?>()) {
      return (data != null ? _ikw8tplm.ReminderDraft.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_isgf2ncs.Shop?>()) {
      return (data != null ? _isgf2ncs.Shop.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iokhesfk.ShopOrder?>()) {
      return (data != null ? _iokhesfk.ShopOrder.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imn3m1ht.SyncEvent?>()) {
      return (data != null ? _imn3m1ht.SyncEvent.fromJson(data) : null) as T;
    }
    if (t == List<_i006nhlw.DraftCommitItem>) {
      return (data as List)
              .map((e) => deserialize<_i006nhlw.DraftCommitItem>(e))
              .toList()
          as T;
    }
    if (t == List<_i8ctgxfn.Product>) {
      return (data as List)
              .map((e) => deserialize<_i8ctgxfn.Product>(e))
              .toList()
          as T;
    }
    if (t == List<_id4xn1l3.Customer>) {
      return (data as List)
              .map((e) => deserialize<_id4xn1l3.Customer>(e))
              .toList()
          as T;
    }
    if (t == List<_i0z7h8rl.DraftAction>) {
      return (data as List)
              .map((e) => deserialize<_i0z7h8rl.DraftAction>(e))
              .toList()
          as T;
    }
    if (t == List<_invkcfhi.Product>) {
      return (data as List)
              .map((e) => deserialize<_invkcfhi.Product>(e))
              .toList()
          as T;
    }
    if (t == List<_i64qxa41.Customer>) {
      return (data as List)
              .map((e) => deserialize<_i64qxa41.Customer>(e))
              .toList()
          as T;
    }
    if (t == List<_i53davng.LedgerEntry>) {
      return (data as List)
              .map((e) => deserialize<_i53davng.LedgerEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_ijdnlzng.ShopOrder>) {
      return (data as List)
              .map((e) => deserialize<_ijdnlzng.ShopOrder>(e))
              .toList()
          as T;
    }
    if (t == List<_iawxb2tj.OrderItem>) {
      return (data as List)
              .map((e) => deserialize<_iawxb2tj.OrderItem>(e))
              .toList()
          as T;
    }
    if (t == List<_i0fsr9c2.ActivityLog>) {
      return (data as List)
              .map((e) => deserialize<_i0fsr9c2.ActivityLog>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ipk33df5.ActivityLog => 'ActivityLog',
      _id4xn1l3.Customer => 'Customer',
      _i33fbxa4.DraftAction => 'DraftAction',
      _ih3nhl5s.DraftCommitInput => 'DraftCommitInput',
      _i006nhlw.DraftCommitItem => 'DraftCommitItem',
      _izw8z7ou.Greeting => 'Greeting',
      _ivha9tke.LedgerEntry => 'LedgerEntry',
      _imuez7sb.OrderItem => 'OrderItem',
      _iyuvqmcl.ParsedDraftItem => 'ParsedDraftItem',
      _i8ctgxfn.Product => 'Product',
      _ie3xb0o3.PulseSummary => 'PulseSummary',
      _ikw8tplm.ReminderDraft => 'ReminderDraft',
      _isgf2ncs.Shop => 'Shop',
      _iokhesfk.ShopOrder => 'ShopOrder',
      _imn3m1ht.SyncEvent => 'SyncEvent',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('shopsaathi.', '');
    }

    switch (data) {
      case _ipk33df5.ActivityLog():
        return 'ActivityLog';
      case _id4xn1l3.Customer():
        return 'Customer';
      case _i33fbxa4.DraftAction():
        return 'DraftAction';
      case _ih3nhl5s.DraftCommitInput():
        return 'DraftCommitInput';
      case _i006nhlw.DraftCommitItem():
        return 'DraftCommitItem';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ivha9tke.LedgerEntry():
        return 'LedgerEntry';
      case _imuez7sb.OrderItem():
        return 'OrderItem';
      case _iyuvqmcl.ParsedDraftItem():
        return 'ParsedDraftItem';
      case _i8ctgxfn.Product():
        return 'Product';
      case _ie3xb0o3.PulseSummary():
        return 'PulseSummary';
      case _ikw8tplm.ReminderDraft():
        return 'ReminderDraft';
      case _isgf2ncs.Shop():
        return 'Shop';
      case _iokhesfk.ShopOrder():
        return 'ShopOrder';
      case _imn3m1ht.SyncEvent():
        return 'SyncEvent';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ActivityLog') {
      return deserialize<_ipk33df5.ActivityLog>(data['data']);
    }
    if (dataClassName == 'Customer') {
      return deserialize<_id4xn1l3.Customer>(data['data']);
    }
    if (dataClassName == 'DraftAction') {
      return deserialize<_i33fbxa4.DraftAction>(data['data']);
    }
    if (dataClassName == 'DraftCommitInput') {
      return deserialize<_ih3nhl5s.DraftCommitInput>(data['data']);
    }
    if (dataClassName == 'DraftCommitItem') {
      return deserialize<_i006nhlw.DraftCommitItem>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'LedgerEntry') {
      return deserialize<_ivha9tke.LedgerEntry>(data['data']);
    }
    if (dataClassName == 'OrderItem') {
      return deserialize<_imuez7sb.OrderItem>(data['data']);
    }
    if (dataClassName == 'ParsedDraftItem') {
      return deserialize<_iyuvqmcl.ParsedDraftItem>(data['data']);
    }
    if (dataClassName == 'Product') {
      return deserialize<_i8ctgxfn.Product>(data['data']);
    }
    if (dataClassName == 'PulseSummary') {
      return deserialize<_ie3xb0o3.PulseSummary>(data['data']);
    }
    if (dataClassName == 'ReminderDraft') {
      return deserialize<_ikw8tplm.ReminderDraft>(data['data']);
    }
    if (dataClassName == 'Shop') {
      return deserialize<_isgf2ncs.Shop>(data['data']);
    }
    if (dataClassName == 'ShopOrder') {
      return deserialize<_iokhesfk.ShopOrder>(data['data']);
    }
    if (dataClassName == 'SyncEvent') {
      return deserialize<_imn3m1ht.SyncEvent>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('shopsaathi', this);
    _iacc.Protocol().registerHostProtocol('shopsaathi', this);
  }

  @override
  String getModuleName() => 'shopsaathi';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
