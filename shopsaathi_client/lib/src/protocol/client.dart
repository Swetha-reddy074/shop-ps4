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
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:shopsaathi_client/src/protocol/activity_log.dart' as _i0fsr9c2;
import 'package:shopsaathi_client/src/protocol/customer.dart' as _i64qxa41;
import 'package:shopsaathi_client/src/protocol/draft_action.dart' as _i0z7h8rl;
import 'package:shopsaathi_client/src/protocol/draft_commit_input.dart'
    as _io9ksim7;
import 'package:shopsaathi_client/src/protocol/greetings/greeting.dart'
    as _i4t2e3xc;
import 'package:shopsaathi_client/src/protocol/ledger_entry.dart' as _i53davng;
import 'package:shopsaathi_client/src/protocol/order_item.dart' as _iawxb2tj;
import 'package:shopsaathi_client/src/protocol/product.dart' as _invkcfhi;
import 'package:shopsaathi_client/src/protocol/pulse_summary.dart' as _ivnhs6hy;
import 'package:shopsaathi_client/src/protocol/reminder_draft.dart'
    as _ix1bxl47;
import 'package:shopsaathi_client/src/protocol/shop.dart' as _iw9syo6l;
import 'package:shopsaathi_client/src/protocol/shop_order.dart' as _ijdnlzng;
import 'package:shopsaathi_client/src/protocol/sync_event.dart' as _itkrnvpb;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Voice and text draft-capture endpoint implementing the ShopSaathi AI pipeline:
/// Gnani Vachana STT v3 -> Structured Extractor -> Guardrail Verifier -> DraftAction.
/// {@category Endpoint}
class EndpointCapture extends _isc.EndpointRef {
  EndpointCapture(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'capture';

  /// Parses a pasted WhatsApp message or manual text entry into a pending [DraftAction].
  _ida.Future<_i0z7h8rl.DraftAction> submitTextDraft(
    String rawText, {
    required String sourceType,
  }) => caller.callServerEndpoint<_i0z7h8rl.DraftAction>(
    'capture',
    'submitTextDraft',
    {
      'rawText': rawText,
      'sourceType': sourceType,
    },
  );

  /// Accepts recorded voice audio bytes, transcribes via Gnani Vachana STT v3
  /// with live shop keyterms, verifies extracted items, and stores a pending [DraftAction].
  _ida.Future<_i0z7h8rl.DraftAction> submitVoiceDraft(
    _idt.ByteData audioBytes,
    String fileExtension, {
    String? languageCode,
  }) => caller.callServerEndpoint<_i0z7h8rl.DraftAction>(
    'capture',
    'submitVoiceDraft',
    {
      'audioBytes': audioBytes,
      'fileExtension': fileExtension,
      'languageCode': languageCode,
    },
  );

  /// Lists all pending drafts for the authenticated shop, newest first.
  _ida.Future<List<_i0z7h8rl.DraftAction>> listPendingDrafts() =>
      caller.callServerEndpoint<List<_i0z7h8rl.DraftAction>>(
        'capture',
        'listPendingDrafts',
        {},
      );

  /// Dismisses a pending draft belonging to the caller's shop.
  _ida.Future<_i0z7h8rl.DraftAction> dismissDraft(int draftId) =>
      caller.callServerEndpoint<_i0z7h8rl.DraftAction>(
        'capture',
        'dismissDraft',
        {'draftId': draftId},
      );

  /// Commits a reviewed draft atomically via [AtomicOpsService.confirmDraftAction].
  _ida.Future<_i0fsr9c2.ActivityLog> confirmDraft(
    _io9ksim7.DraftCommitInput input,
  ) => caller.callServerEndpoint<_i0fsr9c2.ActivityLog>(
    'capture',
    'confirmDraft',
    {'input': input},
  );
}

/// Inventory catalog, aliases, and quick stock adjustment endpoint.
/// {@category Endpoint}
class EndpointCatalog extends _isc.EndpointRef {
  EndpointCatalog(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'catalog';

  /// Lists products for the caller's shop with optional search and low-stock
  /// filtering. Search matches both product name and Hinglish aliases.
  _ida.Future<List<_invkcfhi.Product>> listProducts({
    String? query,
    required bool lowStockOnly,
  }) => caller.callServerEndpoint<List<_invkcfhi.Product>>(
    'catalog',
    'listProducts',
    {
      'query': query,
      'lowStockOnly': lowStockOnly,
    },
  );

  /// Creates or updates a [Product] strictly scoped to the caller's shop.
  _ida.Future<_invkcfhi.Product> upsertProduct(_invkcfhi.Product product) =>
      caller.callServerEndpoint<_invkcfhi.Product>(
        'catalog',
        'upsertProduct',
        {'product': product},
      );

  /// Atomically adjusts a product's stock by [deltaQty] and records a
  /// reversible `stock_adjust` [ActivityLog].
  _ida.Future<_invkcfhi.Product> adjustStock(
    int productId,
    double deltaQty, {
    String? note,
  }) => caller.callServerEndpoint<_invkcfhi.Product>(
    'catalog',
    'adjustStock',
    {
      'productId': productId,
      'deltaQty': deltaQty,
      'note': note,
    },
  );

  /// Deletes a product belonging to the caller's shop.
  _ida.Future<bool> deleteProduct(int productId) =>
      caller.callServerEndpoint<bool>(
        'catalog',
        'deleteProduct',
        {'productId': productId},
      );
}

/// Customer udhaar (khata) ledger, payments, and polite WhatsApp reminders.
/// {@category Endpoint}
class EndpointKhata extends _isc.EndpointRef {
  EndpointKhata(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'khata';

  /// Lists customers for the caller's shop with optional search and overdue
  /// filtering.
  _ida.Future<List<_i64qxa41.Customer>> listCustomers({
    String? query,
    required bool overdueOnly,
  }) => caller.callServerEndpoint<List<_i64qxa41.Customer>>(
    'khata',
    'listCustomers',
    {
      'query': query,
      'overdueOnly': overdueOnly,
    },
  );

  /// Creates or updates a [Customer] strictly scoped to the caller's shop.
  _ida.Future<_i64qxa41.Customer> upsertCustomer(_i64qxa41.Customer customer) =>
      caller.callServerEndpoint<_i64qxa41.Customer>(
        'khata',
        'upsertCustomer',
        {'customer': customer},
      );

  /// Returns chronological ledger entries (newest first) for [customerId].
  _ida.Future<List<_i53davng.LedgerEntry>> listLedgerEntries(int customerId) =>
      caller.callServerEndpoint<List<_i53davng.LedgerEntry>>(
        'khata',
        'listLedgerEntries',
        {'customerId': customerId},
      );

  /// Atomically records a payment against [customerId]'s balance, writes a
  /// reversible [ActivityLog], and broadcasts a live [SyncEvent].
  _ida.Future<_i53davng.LedgerEntry> recordPayment(
    int customerId,
    double amount, {
    String? note,
  }) => caller.callServerEndpoint<_i53davng.LedgerEntry>(
    'khata',
    'recordPayment',
    {
      'customerId': customerId,
      'amount': amount,
      'note': note,
    },
  );

  /// Generates a polite, itemized WhatsApp reminder draft (`wa.me` deep link)
  /// for [customerId].
  _ida.Future<_ix1bxl47.ReminderDraft> generateReminder(
    int customerId, {
    required String tone,
    required String language,
  }) => caller.callServerEndpoint<_ix1bxl47.ReminderDraft>(
    'khata',
    'generateReminder',
    {
      'customerId': customerId,
      'tone': tone,
      'language': language,
    },
  );
}

/// Order listing, line-item inspection, status progression, and cancellation.
/// {@category Endpoint}
class EndpointOrder extends _isc.EndpointRef {
  EndpointOrder(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'order';

  /// Lists orders for the caller's shop, optionally filtered by [status].
  _ida.Future<List<_ijdnlzng.ShopOrder>> listOrders({String? status}) =>
      caller.callServerEndpoint<List<_ijdnlzng.ShopOrder>>(
        'order',
        'listOrders',
        {'status': status},
      );

  /// Returns all [OrderItem] rows for [orderId] after verifying ownership.
  _ida.Future<List<_iawxb2tj.OrderItem>> listOrderItems(int orderId) =>
      caller.callServerEndpoint<List<_iawxb2tj.OrderItem>>(
        'order',
        'listOrderItems',
        {'orderId': orderId},
      );

  /// Advances or changes an order's fulfillment status, logging an
  /// `order_status` [ActivityLog] and broadcasting a live [SyncEvent].
  _ida.Future<_ijdnlzng.ShopOrder> updateOrderStatus(
    int orderId,
    String newStatus,
  ) => caller.callServerEndpoint<_ijdnlzng.ShopOrder>(
    'order',
    'updateOrderStatus',
    {
      'orderId': orderId,
      'newStatus': newStatus,
    },
  );

  /// Atomically cancels [orderId], restores stock for all its line items,
  /// reverses any linked credit ledger charge, logs the action, and broadcasts
  /// a live [SyncEvent].
  _ida.Future<_ijdnlzng.ShopOrder> cancelOrder(
    int orderId, {
    String? reason,
  }) => caller.callServerEndpoint<_ijdnlzng.ShopOrder>(
    'order',
    'cancelOrder',
    {
      'orderId': orderId,
      'reason': reason,
    },
  );
}

/// Core shop profile, daily pulse summary, activity log, and undo endpoint.
/// {@category Endpoint}
class EndpointShop extends _isc.EndpointRef {
  EndpointShop(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'shop';

  /// Returns the authenticated caller's [Shop], auto-provisioning and seeding
  /// "Sharma General Store" on first login.
  _ida.Future<_iw9syo6l.Shop> getCurrentShop() =>
      caller.callServerEndpoint<_iw9syo6l.Shop>(
        'shop',
        'getCurrentShop',
        {},
      );

  /// Updates mutable shop profile settings for the caller's shop.
  _ida.Future<_iw9syo6l.Shop> updateShop(
    String name,
    String defaultLanguage,
    double defaultCreditLimit,
    String? phone,
  ) => caller.callServerEndpoint<_iw9syo6l.Shop>(
    'shop',
    'updateShop',
    {
      'name': name,
      'defaultLanguage': defaultLanguage,
      'defaultCreditLimit': defaultCreditLimit,
      'phone': phone,
    },
  );

  /// Computes the action-first daily operational summary for Today's Pulse.
  _ida.Future<_ivnhs6hy.PulseSummary> getPulseSummary() =>
      caller.callServerEndpoint<_ivnhs6hy.PulseSummary>(
        'shop',
        'getPulseSummary',
        {},
      );

  /// Lists recent immutable activity log entries for the caller's shop.
  _ida.Future<List<_i0fsr9c2.ActivityLog>> listActivityLogs({
    required int limit,
  }) => caller.callServerEndpoint<List<_i0fsr9c2.ActivityLog>>(
    'shop',
    'listActivityLogs',
    {'limit': limit},
  );

  /// Atomically reverts an [ActivityLog] entry owned by the caller's shop.
  _ida.Future<_i0fsr9c2.ActivityLog> undoActivity(int activityId) =>
      caller.callServerEndpoint<_i0fsr9c2.ActivityLog>(
        'shop',
        'undoActivity',
        {'activityId': activityId},
      );
}

/// Real-time Serverpod Stream endpoint pushing shop mutations to all connected
/// mobile and web devices in under 1 second.
/// {@category Endpoint}
class EndpointSync extends _isc.EndpointRef {
  EndpointSync(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'sync';

  /// Yields an initial `connected` heartbeat followed by live [SyncEvent]s
  /// scoped strictly to the authenticated caller's shop channel.
  _ida.Stream<_itkrnvpb.SyncEvent> watchShopEvents() =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_itkrnvpb.SyncEvent>,
        _itkrnvpb.SyncEvent
      >(
        'sync',
        'watchShopEvents',
        {},
        {},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_i4t2e3xc.Greeting> hello(String name) =>
      caller.callServerEndpoint<_i4t2e3xc.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointCapture capture = EndpointCapture(this);

  late final EndpointCatalog catalog = EndpointCatalog(this);

  late final EndpointKhata khata = EndpointKhata(this);

  late final EndpointOrder order = EndpointOrder(this);

  late final EndpointShop shop = EndpointShop(this);

  late final EndpointSync sync = EndpointSync(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'capture': capture,
    'catalog': catalog,
    'khata': khata,
    'order': order,
    'shop': shop,
    'sync': sync,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
