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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'package:shopsaathi_server/src/generated/activity_log.dart' as _ijlov2d9;
import 'package:shopsaathi_server/src/generated/customer.dart' as _itp9cu9o;
import 'package:shopsaathi_server/src/generated/draft_action.dart' as _in6ddxpy;
import 'package:shopsaathi_server/src/generated/ledger_entry.dart' as _imsxv70f;
import 'package:shopsaathi_server/src/generated/order_item.dart' as _i8s4j1yf;
import 'package:shopsaathi_server/src/generated/product.dart' as _i2xthl8r;
import 'package:shopsaathi_server/src/generated/shop_order.dart' as _ij92gauz;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ipk33df5.ActivityLog>,
          _is.getType<_id4xn1l3.Customer>,
          _is.getType<_i33fbxa4.DraftAction>,
          _is.getType<_ih3nhl5s.DraftCommitInput>,
          _is.getType<_i006nhlw.DraftCommitItem>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ivha9tke.LedgerEntry>,
          _is.getType<_imuez7sb.OrderItem>,
          _is.getType<_iyuvqmcl.ParsedDraftItem>,
          _is.getType<_i8ctgxfn.Product>,
          _is.getType<_ie3xb0o3.PulseSummary>,
          _is.getType<_ikw8tplm.ReminderDraft>,
          _is.getType<_isgf2ncs.Shop>,
          _is.getType<_iokhesfk.ShopOrder>,
          _is.getType<_imn3m1ht.SyncEvent>,
          _is.getType<_ipk33df5.ActivityLog?>,
          _is.getType<_id4xn1l3.Customer?>,
          _is.getType<_i33fbxa4.DraftAction?>,
          _is.getType<_ih3nhl5s.DraftCommitInput?>,
          _is.getType<_i006nhlw.DraftCommitItem?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_ivha9tke.LedgerEntry?>,
          _is.getType<_imuez7sb.OrderItem?>,
          _is.getType<_iyuvqmcl.ParsedDraftItem?>,
          _is.getType<_i8ctgxfn.Product?>,
          _is.getType<_ie3xb0o3.PulseSummary?>,
          _is.getType<_ikw8tplm.ReminderDraft?>,
          _is.getType<_isgf2ncs.Shop?>,
          _is.getType<_iokhesfk.ShopOrder?>,
          _is.getType<_imn3m1ht.SyncEvent?>,
          _is.getType<List<_i006nhlw.DraftCommitItem>>,
          _is.getType<List<_i8ctgxfn.Product>>,
          _is.getType<List<_id4xn1l3.Customer>>,
          _is.getType<List<_in6ddxpy.DraftAction>>,
          _is.getType<List<_i2xthl8r.Product>>,
          _is.getType<List<_itp9cu9o.Customer>>,
          _is.getType<List<_imsxv70f.LedgerEntry>>,
          _is.getType<List<_ij92gauz.ShopOrder>>,
          _is.getType<List<_i8s4j1yf.OrderItem>>,
          _is.getType<List<_ijlov2d9.ActivityLog>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'activity_log',
      dartName: 'ActivityLog',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'shopId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'actorId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'actionType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'entityType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'entityId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'summary',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'beforeJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'afterJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sourceSnippet',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isReverted',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'activity_shop_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'customer',
      dartName: 'Customer',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'shopId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'balanceDue',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'creditLimit',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lastActivityAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'customer_shop_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'customer_shop_name_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'draft_action',
      dartName: 'DraftAction',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'shopId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'sourceType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'rawText',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'audioStoragePath',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'intentType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'parsedJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'warningsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'confidence',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'parserUsed',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'draft_shop_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'ledger_entry',
      dartName: 'LedgerEntry',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'shopId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'customerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'entryType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'amount',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'note',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ledger_shop_customer_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'customerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'order_item',
      dartName: 'OrderItem',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'shopId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'orderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'productName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'unit',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'unitPrice',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lineTotal',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'order_item_order_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'orderId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'product',
      dartName: 'Product',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'shopId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'unit',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'price',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'stockQty',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lowStockThreshold',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'aliasesCsv',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'product_shop_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'product_shop_name_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'shop',
      dartName: 'Shop',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'defaultLanguage',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'defaultCreditLimit',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'shop_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'shop_order',
      dartName: 'ShopOrder',
      schema: 'public',
      module: 'shopsaathi',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'shopId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'customerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'customerName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'draftActionId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'paymentMode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'totalAmount',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'note',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'dueDate',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'order_shop_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'shopId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_ipk33df5.ActivityLog?>()) {
      return (data != null ? _ipk33df5.ActivityLog.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_id4xn1l3.Customer?>()) {
      return (data != null ? _id4xn1l3.Customer.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i33fbxa4.DraftAction?>()) {
      return (data != null ? _i33fbxa4.DraftAction.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih3nhl5s.DraftCommitInput?>()) {
      return (data != null ? _ih3nhl5s.DraftCommitInput.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i006nhlw.DraftCommitItem?>()) {
      return (data != null ? _i006nhlw.DraftCommitItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ivha9tke.LedgerEntry?>()) {
      return (data != null ? _ivha9tke.LedgerEntry.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imuez7sb.OrderItem?>()) {
      return (data != null ? _imuez7sb.OrderItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iyuvqmcl.ParsedDraftItem?>()) {
      return (data != null ? _iyuvqmcl.ParsedDraftItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8ctgxfn.Product?>()) {
      return (data != null ? _i8ctgxfn.Product.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ie3xb0o3.PulseSummary?>()) {
      return (data != null ? _ie3xb0o3.PulseSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikw8tplm.ReminderDraft?>()) {
      return (data != null ? _ikw8tplm.ReminderDraft.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_isgf2ncs.Shop?>()) {
      return (data != null ? _isgf2ncs.Shop.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iokhesfk.ShopOrder?>()) {
      return (data != null ? _iokhesfk.ShopOrder.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imn3m1ht.SyncEvent?>()) {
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
    if (t == List<_in6ddxpy.DraftAction>) {
      return (data as List)
              .map((e) => deserialize<_in6ddxpy.DraftAction>(e))
              .toList()
          as T;
    }
    if (t == List<_i2xthl8r.Product>) {
      return (data as List)
              .map((e) => deserialize<_i2xthl8r.Product>(e))
              .toList()
          as T;
    }
    if (t == List<_itp9cu9o.Customer>) {
      return (data as List)
              .map((e) => deserialize<_itp9cu9o.Customer>(e))
              .toList()
          as T;
    }
    if (t == List<_imsxv70f.LedgerEntry>) {
      return (data as List)
              .map((e) => deserialize<_imsxv70f.LedgerEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_ij92gauz.ShopOrder>) {
      return (data as List)
              .map((e) => deserialize<_ij92gauz.ShopOrder>(e))
              .toList()
          as T;
    }
    if (t == List<_i8s4j1yf.OrderItem>) {
      return (data as List)
              .map((e) => deserialize<_i8s4j1yf.OrderItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ijlov2d9.ActivityLog>) {
      return (data as List)
              .map((e) => deserialize<_ijlov2d9.ActivityLog>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('shopsaathi', this);
    _iacs.Protocol().registerHostProtocol('shopsaathi', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ipk33df5.ActivityLog:
        return _ipk33df5.ActivityLog.t;
      case _id4xn1l3.Customer:
        return _id4xn1l3.Customer.t;
      case _i33fbxa4.DraftAction:
        return _i33fbxa4.DraftAction.t;
      case _ivha9tke.LedgerEntry:
        return _ivha9tke.LedgerEntry.t;
      case _imuez7sb.OrderItem:
        return _imuez7sb.OrderItem.t;
      case _i8ctgxfn.Product:
        return _i8ctgxfn.Product.t;
      case _isgf2ncs.Shop:
        return _isgf2ncs.Shop.t;
      case _iokhesfk.ShopOrder:
        return _iokhesfk.ShopOrder.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
