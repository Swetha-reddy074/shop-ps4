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
import 'dart:typed_data' as _idt;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'package:shopsaathi_server/src/generated/customer.dart' as _itp9cu9o;
import 'package:shopsaathi_server/src/generated/draft_commit_input.dart'
    as _iqaqaw5w;
import 'package:shopsaathi_server/src/generated/product.dart' as _i2xthl8r;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/capture_endpoint.dart' as _idcifzz1;
import '../endpoints/catalog_endpoint.dart' as _i32f0vjp;
import '../endpoints/khata_endpoint.dart' as _irdjnmyy;
import '../endpoints/order_endpoint.dart' as _itwfdqvf;
import '../endpoints/shop_endpoint.dart' as _i4fqeydl;
import '../endpoints/sync_endpoint.dart' as _i609im4b;
import '../greetings/greeting_endpoint.dart' as _il624ik7;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'capture': _idcifzz1.CaptureEndpoint()
        ..initialize(
          server,
          'capture',
          null,
        ),
      'catalog': _i32f0vjp.CatalogEndpoint()
        ..initialize(
          server,
          'catalog',
          null,
        ),
      'khata': _irdjnmyy.KhataEndpoint()
        ..initialize(
          server,
          'khata',
          null,
        ),
      'order': _itwfdqvf.OrderEndpoint()
        ..initialize(
          server,
          'order',
          null,
        ),
      'shop': _i4fqeydl.ShopEndpoint()
        ..initialize(
          server,
          'shop',
          null,
        ),
      'sync': _i609im4b.SyncEndpoint()
        ..initialize(
          server,
          'sync',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startOtpLogin(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyOtpLoginCode(
                    session,
                    otpLoginRequestId: params['otpLoginRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpLogin(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                  ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpRegistration(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['capture'] = _is.EndpointConnector(
      name: 'capture',
      endpoint: endpoints['capture']!,
      methodConnectors: {
        'submitTextDraft': _is.MethodConnector(
          name: 'submitTextDraft',
          params: {
            'rawText': _is.ParameterDescription(
              name: 'rawText',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'sourceType': _is.ParameterDescription(
              name: 'sourceType',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['capture'] as _idcifzz1.CaptureEndpoint)
                  .submitTextDraft(
                    session,
                    params['rawText'],
                    sourceType: params['sourceType'],
                  ),
        ),
        'submitVoiceDraft': _is.MethodConnector(
          name: 'submitVoiceDraft',
          params: {
            'audioBytes': _is.ParameterDescription(
              name: 'audioBytes',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
            'fileExtension': _is.ParameterDescription(
              name: 'fileExtension',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'languageCode': _is.ParameterDescription(
              name: 'languageCode',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['capture'] as _idcifzz1.CaptureEndpoint)
                  .submitVoiceDraft(
                    session,
                    params['audioBytes'],
                    params['fileExtension'],
                    languageCode: params['languageCode'],
                  ),
        ),
        'listPendingDrafts': _is.MethodConnector(
          name: 'listPendingDrafts',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['capture'] as _idcifzz1.CaptureEndpoint)
                  .listPendingDrafts(session),
        ),
        'dismissDraft': _is.MethodConnector(
          name: 'dismissDraft',
          params: {
            'draftId': _is.ParameterDescription(
              name: 'draftId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['capture'] as _idcifzz1.CaptureEndpoint)
                  .dismissDraft(
                    session,
                    params['draftId'],
                  ),
        ),
        'confirmDraft': _is.MethodConnector(
          name: 'confirmDraft',
          params: {
            'input': _is.ParameterDescription(
              name: 'input',
              type: _is.getType<_iqaqaw5w.DraftCommitInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['capture'] as _idcifzz1.CaptureEndpoint)
                  .confirmDraft(
                    session,
                    params['input'],
                  ),
        ),
      },
    );
    connectors['catalog'] = _is.EndpointConnector(
      name: 'catalog',
      endpoint: endpoints['catalog']!,
      methodConnectors: {
        'listProducts': _is.MethodConnector(
          name: 'listProducts',
          params: {
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'lowStockOnly': _is.ParameterDescription(
              name: 'lowStockOnly',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['catalog'] as _i32f0vjp.CatalogEndpoint)
                  .listProducts(
                    session,
                    query: params['query'],
                    lowStockOnly: params['lowStockOnly'],
                  ),
        ),
        'upsertProduct': _is.MethodConnector(
          name: 'upsertProduct',
          params: {
            'product': _is.ParameterDescription(
              name: 'product',
              type: _is.getType<_i2xthl8r.Product>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['catalog'] as _i32f0vjp.CatalogEndpoint)
                  .upsertProduct(
                    session,
                    params['product'],
                  ),
        ),
        'adjustStock': _is.MethodConnector(
          name: 'adjustStock',
          params: {
            'productId': _is.ParameterDescription(
              name: 'productId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'deltaQty': _is.ParameterDescription(
              name: 'deltaQty',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['catalog'] as _i32f0vjp.CatalogEndpoint)
                  .adjustStock(
                    session,
                    params['productId'],
                    params['deltaQty'],
                    note: params['note'],
                  ),
        ),
        'deleteProduct': _is.MethodConnector(
          name: 'deleteProduct',
          params: {
            'productId': _is.ParameterDescription(
              name: 'productId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['catalog'] as _i32f0vjp.CatalogEndpoint)
                  .deleteProduct(
                    session,
                    params['productId'],
                  ),
        ),
      },
    );
    connectors['khata'] = _is.EndpointConnector(
      name: 'khata',
      endpoint: endpoints['khata']!,
      methodConnectors: {
        'listCustomers': _is.MethodConnector(
          name: 'listCustomers',
          params: {
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'overdueOnly': _is.ParameterDescription(
              name: 'overdueOnly',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['khata'] as _irdjnmyy.KhataEndpoint).listCustomers(
                    session,
                    query: params['query'],
                    overdueOnly: params['overdueOnly'],
                  ),
        ),
        'upsertCustomer': _is.MethodConnector(
          name: 'upsertCustomer',
          params: {
            'customer': _is.ParameterDescription(
              name: 'customer',
              type: _is.getType<_itp9cu9o.Customer>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['khata'] as _irdjnmyy.KhataEndpoint)
                  .upsertCustomer(
                    session,
                    params['customer'],
                  ),
        ),
        'listLedgerEntries': _is.MethodConnector(
          name: 'listLedgerEntries',
          params: {
            'customerId': _is.ParameterDescription(
              name: 'customerId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['khata'] as _irdjnmyy.KhataEndpoint)
                  .listLedgerEntries(
                    session,
                    params['customerId'],
                  ),
        ),
        'recordPayment': _is.MethodConnector(
          name: 'recordPayment',
          params: {
            'customerId': _is.ParameterDescription(
              name: 'customerId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'amount': _is.ParameterDescription(
              name: 'amount',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['khata'] as _irdjnmyy.KhataEndpoint).recordPayment(
                    session,
                    params['customerId'],
                    params['amount'],
                    note: params['note'],
                  ),
        ),
        'generateReminder': _is.MethodConnector(
          name: 'generateReminder',
          params: {
            'customerId': _is.ParameterDescription(
              name: 'customerId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'tone': _is.ParameterDescription(
              name: 'tone',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'language': _is.ParameterDescription(
              name: 'language',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['khata'] as _irdjnmyy.KhataEndpoint)
                  .generateReminder(
                    session,
                    params['customerId'],
                    tone: params['tone'],
                    language: params['language'],
                  ),
        ),
      },
    );
    connectors['order'] = _is.EndpointConnector(
      name: 'order',
      endpoint: endpoints['order']!,
      methodConnectors: {
        'listOrders': _is.MethodConnector(
          name: 'listOrders',
          params: {
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['order'] as _itwfdqvf.OrderEndpoint).listOrders(
                    session,
                    status: params['status'],
                  ),
        ),
        'listOrderItems': _is.MethodConnector(
          name: 'listOrderItems',
          params: {
            'orderId': _is.ParameterDescription(
              name: 'orderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['order'] as _itwfdqvf.OrderEndpoint)
                  .listOrderItems(
                    session,
                    params['orderId'],
                  ),
        ),
        'updateOrderStatus': _is.MethodConnector(
          name: 'updateOrderStatus',
          params: {
            'orderId': _is.ParameterDescription(
              name: 'orderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'newStatus': _is.ParameterDescription(
              name: 'newStatus',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['order'] as _itwfdqvf.OrderEndpoint)
                  .updateOrderStatus(
                    session,
                    params['orderId'],
                    params['newStatus'],
                  ),
        ),
        'cancelOrder': _is.MethodConnector(
          name: 'cancelOrder',
          params: {
            'orderId': _is.ParameterDescription(
              name: 'orderId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['order'] as _itwfdqvf.OrderEndpoint).cancelOrder(
                    session,
                    params['orderId'],
                    reason: params['reason'],
                  ),
        ),
      },
    );
    connectors['shop'] = _is.EndpointConnector(
      name: 'shop',
      endpoint: endpoints['shop']!,
      methodConnectors: {
        'getCurrentShop': _is.MethodConnector(
          name: 'getCurrentShop',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['shop'] as _i4fqeydl.ShopEndpoint)
                  .getCurrentShop(session),
        ),
        'updateShop': _is.MethodConnector(
          name: 'updateShop',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'defaultLanguage': _is.ParameterDescription(
              name: 'defaultLanguage',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'defaultCreditLimit': _is.ParameterDescription(
              name: 'defaultCreditLimit',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'phone': _is.ParameterDescription(
              name: 'phone',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['shop'] as _i4fqeydl.ShopEndpoint).updateShop(
                    session,
                    params['name'],
                    params['defaultLanguage'],
                    params['defaultCreditLimit'],
                    params['phone'],
                  ),
        ),
        'getPulseSummary': _is.MethodConnector(
          name: 'getPulseSummary',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['shop'] as _i4fqeydl.ShopEndpoint)
                  .getPulseSummary(session),
        ),
        'listActivityLogs': _is.MethodConnector(
          name: 'listActivityLogs',
          params: {
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['shop'] as _i4fqeydl.ShopEndpoint)
                  .listActivityLogs(
                    session,
                    limit: params['limit'],
                  ),
        ),
        'undoActivity': _is.MethodConnector(
          name: 'undoActivity',
          params: {
            'activityId': _is.ParameterDescription(
              name: 'activityId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['shop'] as _i4fqeydl.ShopEndpoint).undoActivity(
                    session,
                    params['activityId'],
                  ),
        ),
      },
    );
    connectors['sync'] = _is.EndpointConnector(
      name: 'sync',
      endpoint: endpoints['sync']!,
      methodConnectors: {
        'watchShopEvents': _is.MethodStreamConnector(
          name: 'watchShopEvents',
          params: {},
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['sync'] as _i609im4b.SyncEndpoint)
                  .watchShopEvents(session),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
  }
}
