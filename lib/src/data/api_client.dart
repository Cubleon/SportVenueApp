import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef ApiJsonObject = Map<String, dynamic>;
typedef ApiJsonList = List<ApiJsonObject>;
typedef ApiTokensChanged = FutureOr<void> Function(ApiTokenPair? tokens);

const String _configuredApiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Resolves the API root used by [SportVenueApiClient].
///
/// Override it at build/run time with:
/// `--dart-define=API_BASE_URL=https://example.com/api/v1`.
String resolveApiBaseUrl({
  String configuredUrl = _configuredApiBaseUrl,
  bool? isWeb,
  TargetPlatform? targetPlatform,
}) {
  final override = configuredUrl.trim();
  if (override.isNotEmpty) {
    return _withoutTrailingSlashes(override);
  }

  final web = isWeb ?? kIsWeb;
  final platform = targetPlatform ?? defaultTargetPlatform;
  final host = !web && platform == TargetPlatform.android
      ? '10.0.2.2'
      : 'localhost';
  return 'http://$host:8000/api/v1';
}

enum ApiExceptionKind { authentication, http, invalidResponse, network }

class ApiRegistration {
  const ApiRegistration({
    required this.login,
    required this.password,
    required this.phone,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.middleName = '',
    required this.consentAccepted,
    required this.termsAccepted,
  });

  final String login;
  final String password;
  final String phone;
  final String email;
  final String firstName;
  final String lastName;
  final String middleName;
  final bool consentAccepted;
  final bool termsAccepted;

  ApiJsonObject toJson() => {
    'login': login.trim(),
    'password': password,
    'phone': phone.trim(),
    'email': email.trim(),
    'name': firstName.trim(),
    'last_name': lastName.trim(),
    'middle_name': middleName.trim().isEmpty ? null : middleName.trim(),
    'consent_accepted': consentAccepted,
    'terms_accepted': termsAccepted,
  };
}

/// A failure reported by the API transport layer.
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.details,
    this.uri,
    this.responseBody,
    this.cause,
  });

  final ApiExceptionKind kind;
  final String message;
  final int? statusCode;
  final Object? details;
  final Uri? uri;
  final String? responseBody;
  final Object? cause;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() {
    final status = statusCode == null ? '' : ' ($statusCode)';
    return 'ApiException$status: $message';
  }
}

/// The rotating access/refresh token pair returned by the API.
class ApiTokenPair {
  const ApiTokenPair({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresAt,
  });

  factory ApiTokenPair.fromJson(ApiJsonObject json) {
    final accessToken = _requiredString(json, 'access_token');
    final refreshToken = _requiredString(json, 'refresh_token');
    final tokenType = _requiredString(json, 'token_type');
    final expiresAtText = _requiredString(json, 'expires_at');
    final expiresAt = DateTime.tryParse(expiresAtText);
    if (expiresAt == null) {
      throw const FormatException('expires_at must be an ISO-8601 date-time');
    }

    return ApiTokenPair(
      accessToken: accessToken,
      refreshToken: refreshToken,
      tokenType: tokenType,
      expiresAt: expiresAt,
    );
  }

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final DateTime expiresAt;

  ApiJsonObject toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'token_type': tokenType,
    'expires_at': expiresAt.toIso8601String(),
  };
}

class ApiPhoneChallenge {
  const ApiPhoneChallenge({
    required this.id,
    required this.expiresAt,
    required this.callPhone,
    required this.callPhonePretty,
  });

  factory ApiPhoneChallenge.fromJson(ApiJsonObject json) {
    final id = _requiredString(json, 'challenge_id');
    final expiresAt = DateTime.tryParse(_requiredString(json, 'expires_at'));
    if (expiresAt == null) {
      throw const FormatException('expires_at must be an ISO-8601 date-time');
    }
    final callPhone = _requiredString(json, 'call_phone');
    if (!RegExp(r'^\+[1-9][0-9]{6,14}$').hasMatch(callPhone)) {
      throw const FormatException('call_phone must be an international number');
    }
    return ApiPhoneChallenge(
      id: id,
      expiresAt: expiresAt,
      callPhone: callPhone,
      callPhonePretty: _requiredString(json, 'call_phone_pretty'),
    );
  }

  final String id;
  final DateTime expiresAt;
  final String callPhone;
  final String callPhonePretty;
}

class ApiEmailChallenge {
  const ApiEmailChallenge({
    required this.id,
    required this.expiresAt,
    required this.resendAvailableAt,
  });

  factory ApiEmailChallenge.fromJson(ApiJsonObject json) {
    final expiresAt = DateTime.tryParse(_requiredString(json, 'expires_at'));
    final resendAt = DateTime.tryParse(
      _requiredString(json, 'resend_available_at'),
    );
    if (expiresAt == null || resendAt == null) {
      throw const FormatException('Email challenge dates must be ISO-8601');
    }
    return ApiEmailChallenge(
      id: _requiredString(json, 'challenge_id'),
      expiresAt: expiresAt,
      resendAvailableAt: resendAt,
    );
  }

  final String id;
  final DateTime expiresAt;
  final DateTime resendAvailableAt;
}

enum PhoneCallStatus { pending, confirmed, expired }

class ApiPhoneCallStatus {
  const ApiPhoneCallStatus({required this.status, this.tokens});

  factory ApiPhoneCallStatus.fromJson(ApiJsonObject json) {
    final status = switch (json['status']) {
      'pending' => PhoneCallStatus.pending,
      'confirmed' => PhoneCallStatus.confirmed,
      'expired' => PhoneCallStatus.expired,
      _ => throw const FormatException('Unknown call status'),
    };
    final tokens = json['tokens'];
    if (status == PhoneCallStatus.confirmed) {
      if (tokens is! ApiJsonObject) {
        throw const FormatException('Confirmed call must include tokens');
      }
      return ApiPhoneCallStatus(
        status: status,
        tokens: ApiTokenPair.fromJson(tokens),
      );
    }
    if (tokens != null) {
      throw const FormatException('Unconfirmed call must not include tokens');
    }
    return ApiPhoneCallStatus(status: status);
  }

  final PhoneCallStatus status;
  final ApiTokenPair? tokens;
}

/// HTTP transport for the SportVenue FastAPI service.
///
/// Tokens are kept in memory. Use [onTokensChanged] to persist rotated tokens,
/// and pass them back through [initialTokens] when rebuilding the client.
class SportVenueApiClient {
  SportVenueApiClient({
    String? baseUrl,
    http.Client? httpClient,
    ApiTokenPair? initialTokens,
    this.onTokensChanged,
    this.requestTimeout = const Duration(seconds: 20),
    Map<String, String> defaultHeaders = const {},
  }) : _baseUri = _parseBaseUrl(baseUrl ?? resolveApiBaseUrl()),
       _httpClient = httpClient ?? http.Client(),
       _tokens = initialTokens,
       _defaultHeaders = Map.unmodifiable(defaultHeaders);

  final Uri _baseUri;
  final http.Client _httpClient;
  final Map<String, String> _defaultHeaders;
  final ApiTokensChanged? onTokensChanged;
  final Duration requestTimeout;

  final Set<ApiTokensChanged> _tokenListeners = {};
  Future<void>? _tokensPersisted;

  /// Completes when all preceding token changes have reached device storage.
  Future<void> get tokensPersisted => _tokensPersisted ?? Future<void>.value();

  void addTokensListener(ApiTokensChanged listener) {
    _tokenListeners.add(listener);
  }

  void removeTokensListener(ApiTokensChanged listener) {
    _tokenListeners.remove(listener);
  }

  ApiTokenPair? _tokens;
  Future<ApiTokenPair>? _refreshInFlight;
  int _tokenGeneration = 0;
  int _sessionGeneration = 0;
  int? _refreshGeneration;
  bool _isClosed = false;

  Uri get baseUri => _baseUri;
  ApiTokenPair? get tokens => _tokens;
  bool get isAuthenticated => _tokens != null;

  void setTokens(ApiTokenPair tokens) {
    _ensureOpen();
    _replaceTokens(tokens);
  }

  void clearTokens() {
    _ensureOpen();
    _replaceTokens(null);
  }

  Future<ApiPhoneChallenge> startPhoneCall({
    required String phone,
    required bool consentAccepted,
    String accountType = 'player',
  }) async {
    final response = await _send(
      'POST',
      const ['auth', 'call', 'start'],
      body: {
        'phone': phone,
        'consent_accepted': consentAccepted,
        if (accountType != 'player') 'account_type': accountType,
      },
    );
    return ApiPhoneChallenge.fromJson(_parseObject(response));
  }

  Future<ApiPhoneCallStatus> checkPhoneCall({
    required String challengeId,
  }) async {
    final response = await _send(
      'POST',
      const ['auth', 'call', 'status'],
      body: {'challenge_id': challengeId},
    );
    // The controller accepts tokens only while this challenge is still active.
    return ApiPhoneCallStatus.fromJson(_parseObject(response));
  }

  Future<ApiTokenPair> developerLogin({String accountType = 'player'}) async {
    final response = await _send('POST', const [
      'auth',
      'dev',
    ], body: accountType == 'player' ? null : {'account_type': accountType});
    return ApiTokenPair.fromJson(_parseObject(response));
  }

  Future<ApiEmailChallenge> startEmailLogin({
    required String email,
    required bool consentAccepted,
    String accountType = 'player',
  }) async {
    final response = await _send(
      'POST',
      const ['auth', 'email', 'start'],
      body: {
        'email': email,
        'consent_accepted': consentAccepted,
        if (accountType != 'player') 'account_type': accountType,
      },
    );
    return ApiEmailChallenge.fromJson(_parseObject(response));
  }

  Future<ApiTokenPair> verifyEmailCode({
    required String challengeId,
    required String code,
  }) async {
    final response = await _send(
      'POST',
      const ['auth', 'email', 'verify'],
      body: {'challenge_id': challengeId, 'code': code},
    );
    // The controller accepts tokens only while this challenge is active.
    return ApiTokenPair.fromJson(_parseObject(response));
  }

  /// Rotates both tokens. A failed refresh with a 401 clears local tokens.
  Future<ApiTokenPair> refreshTokens() {
    _ensureOpen();
    final existing = _refreshInFlight;
    if (existing != null && _refreshGeneration == _tokenGeneration) {
      return existing;
    }

    final generation = _tokenGeneration;
    final refresh = _performRefresh(generation);
    _refreshInFlight = refresh;
    _refreshGeneration = generation;
    return refresh.whenComplete(() {
      if (identical(_refreshInFlight, refresh)) {
        _refreshInFlight = null;
        _refreshGeneration = null;
      }
    });
  }

  Future<ApiTokenPair> login({
    required String login,
    required String password,
  }) async => ApiTokenPair.fromJson(
    _parseObject(
      await _send(
        'POST',
        const ['auth', 'login'],
        body: {'login': login, 'password': password},
      ),
    ),
  );

  Future<ApiTokenPair> register(ApiRegistration registration) async =>
      ApiTokenPair.fromJson(
        _parseObject(
          await _send('POST', const [
            'auth',
            'register',
          ], body: registration.toJson()),
        ),
      );

  Future<ApiTokenPair> loginClub({
    required String login,
    required String password,
  }) async {
    final response = await _send(
      'POST',
      const ['auth', 'club', 'login'],
      body: {'login': login, 'password': password},
    );
    return ApiTokenPair.fromJson(_parseObject(response));
  }

  Future<ApiTokenPair> loginModerator({
    required String login,
    required String password,
  }) async => ApiTokenPair.fromJson(
    _parseObject(
      await _send(
        'POST',
        const ['auth', 'moderator', 'login'],
        body: {'login': login, 'password': password},
      ),
    ),
  );

  Future<ApiJsonList> listVenueSubmissions({bool moderation = false}) async =>
      _parseObjectList(
        await _send(
          'GET',
          moderation
              ? const ['moderator', 'venue-submissions']
              : const ['venue-submissions'],
          authenticated: true,
        ),
      );

  Future<ApiJsonObject> submitPublicVenue(ApiJsonObject data) async =>
      _parseObject(
        await _send(
          'POST',
          const ['venue-submissions'],
          body: data,
          authenticated: true,
        ),
      );

  Future<ApiJsonObject> reviewVenueSubmission(
    String id, {
    required bool approve,
  }) async => _parseObject(
    await _send('POST', [
      'moderator',
      'venue-submissions',
      id,
      approve ? 'approve' : 'reject',
    ], authenticated: true),
  );

  Future<ApiJsonObject> updateClubAccountName(String name) async =>
      _parseObject(
        await _send(
          'PATCH',
          const ['club', 'account'],
          body: {'club_name': name},
          authenticated: true,
        ),
      );

  Future<ApiJsonList> listManagedClubs() async => _parseObjectList(
    await _send('GET', const ['club', 'clubs'], authenticated: true),
  );

  Future<ApiJsonList> listClubBookings() async => _parseObjectList(
    await _send('GET', const ['club', 'bookings'], authenticated: true),
  );

  Future<void> decideClubBooking(
    String bookingId, {
    required bool confirm,
  }) async {
    await _send(
      'POST',
      ['club', 'bookings', bookingId, 'decision'],
      body: {'status': confirm ? 'confirmed' : 'rejected'},
      authenticated: true,
    );
  }

  Future<ApiJsonList> listClubRefundExpenses() async => _parseObjectList(
    await _send('GET', const ['club', 'refund-expenses'], authenticated: true),
  );

  Future<void> reportClubRefundExpenses(
    String bookingId,
    String shareId,
    int expenses,
  ) async {
    await _send(
      'POST',
      ['club', 'bookings', bookingId, 'shares', shareId, 'expenses'],
      body: {'expenses': expenses},
      authenticated: true,
    );
  }

  Future<ApiJsonObject> createManagedClub({
    required Map<String, Object?> data,
  }) async => _parseObject(
    await _send(
      'POST',
      const ['club', 'clubs'],
      body: data,
      authenticated: true,
    ),
  );

  Future<ApiJsonObject> updateManagedClub(
    String clubId, {
    required Map<String, Object?> data,
  }) async => _parseObject(
    await _send(
      'PATCH',
      ['club', 'clubs', clubId],
      body: data,
      authenticated: true,
    ),
  );

  Future<void> deleteManagedClub(String clubId) async {
    await _send('DELETE', ['club', 'clubs', clubId], authenticated: true);
  }

  Future<ApiJsonList> listManagedVenues() async => _parseObjectList(
    await _send('GET', const ['club', 'venues'], authenticated: true),
  );

  Future<ApiJsonObject> createManagedVenue(
    String clubId, {
    required Map<String, Object?> data,
  }) async => _parseObject(
    await _send(
      'POST',
      ['club', 'clubs', clubId, 'venues'],
      body: data,
      authenticated: true,
    ),
  );

  Future<ApiJsonObject> updateManagedVenue(
    String venueId, {
    required Map<String, Object?> data,
  }) async => _parseObject(
    await _send(
      'PATCH',
      ['club', 'venues', venueId],
      body: data,
      authenticated: true,
    ),
  );

  Future<void> deleteManagedVenue(String venueId) async {
    await _send('DELETE', ['club', 'venues', venueId], authenticated: true);
  }

  Future<ApiJsonList> listManagedAvailability(String venueId) async =>
      _parseObjectList(
        await _send('GET', [
          'club',
          'venues',
          venueId,
          'availability',
        ], authenticated: true),
      );

  Future<ApiJsonObject> publishManagedAvailability(
    String venueId, {
    required DateTime startsAt,
    required DateTime endsAt,
  }) async => _parseObject(
    await _send(
      'POST',
      ['club', 'venues', venueId, 'availability'],
      body: {
        'starts_at': startsAt.toUtc().toIso8601String(),
        'ends_at': endsAt.toUtc().toIso8601String(),
      },
      authenticated: true,
    ),
  );

  Future<void> deleteManagedAvailability(
    String venueId,
    String windowId,
  ) async {
    await _send('DELETE', [
      'club',
      'venues',
      venueId,
      'availability',
      windowId,
    ], authenticated: true);
  }

  Future<ApiJsonList> listSports() async {
    final response = await _send('GET', const ['sports']);
    return _parseObjectList(response);
  }

  Future<ApiJsonList> listVenues({
    String cityId = 'moscow',
    String? sportId,
    String? query,
  }) async {
    final response = await _send(
      'GET',
      const ['venues'],
      query: {'city_id': cityId, 'sport_id': sportId, 'q': query},
    );
    return _parseObjectList(response);
  }

  Future<ApiJsonObject> getVenue(String venueId) async {
    final response = await _send('GET', ['venues', venueId]);
    return _parseObject(response);
  }

  Future<ApiJsonList> listVenueSlots(
    String venueId, {
    DateTime? day,
    int durationMinutes = 60,
  }) async {
    final response = await _send(
      'GET',
      ['venues', venueId, 'slots'],
      query: {
        'day': day == null ? null : _dateOnly(day),
        'duration_minutes': '$durationMinutes',
      },
    );
    return _parseObjectList(response);
  }

  Future<ApiJsonObject> createSlotLock(
    String venueId, {
    required DateTime startsAt,
    required int durationMinutes,
  }) async {
    final response = await _send(
      'POST',
      ['venues', venueId, 'locks'],
      authenticated: true,
      body: {
        'starts_at': startsAt.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
      },
    );
    return _parseObject(response);
  }

  Future<ApiJsonObject> getMe() async {
    final response = await _send('GET', const ['me'], authenticated: true);
    return _parseObject(response);
  }

  Future<ApiJsonObject> updateMe({
    String? name,
    String? lastName,
    String? middleName,
    String? avatarUrl,
    DateTime? birthDate,
    String? gender,
    String? cityId,
    double? latitude,
    double? longitude,
    Iterable<String>? preferredSportIds,
    bool? showPublicProfile,
  }) async {
    final body = <String, Object?>{
      'name': ?name,
      'last_name': ?lastName,
      'middle_name': ?middleName,
      'avatar_url': ?avatarUrl,
      if (birthDate != null) 'birth_date': _dateOnly(birthDate),
      'gender': ?gender,
      'city_id': ?cityId,
      'geo_lat': ?latitude,
      'geo_lng': ?longitude,
      'show_public_profile': ?showPublicProfile,
      if (preferredSportIds != null)
        'preferred_sport_ids': preferredSportIds.toList(growable: false),
    };
    final response = await _send(
      'PATCH',
      const ['me'],
      authenticated: true,
      body: body,
    );
    return _parseObject(response);
  }

  Future<ApiJsonObject> updatePreferences(Iterable<String> preferredSportIds) {
    return updateMe(preferredSportIds: preferredSportIds);
  }

  Future<ApiJsonList> listBookings() async {
    final response = await _send('GET', const [
      'bookings',
    ], authenticated: true);
    return _parseObjectList(response);
  }

  Future<ApiJsonObject> getBooking(
    String bookingId, {
    String? inviteToken,
  }) async {
    final response = await _send(
      'GET',
      ['bookings', bookingId],
      query: {'invite_token': inviteToken},
      authenticated: isAuthenticated || inviteToken == null,
    );
    return _parseObject(response);
  }

  Future<ApiJsonObject> createBooking({
    required String venueId,
    required DateTime startsAt,
    required int durationMinutes,
    required int players,
    required String paymentMode,
  }) async {
    final response = await _send(
      'POST',
      const ['bookings'],
      authenticated: true,
      body: {
        'venue_id': venueId,
        'starts_at': startsAt.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'players': players,
        'payment_mode': paymentMode,
      },
    );
    return _parseObject(response);
  }

  Future<ApiJsonObject> joinBookingShare(
    String bookingId, {
    String? inviteToken,
  }) async {
    final response = await _send(
      'POST',
      ['bookings', bookingId, 'shares'],
      authenticated: true,
      body: {'invite_token': ?inviteToken},
    );
    return _parseObject(response);
  }

  Future<ApiJsonObject> cancelBooking(String bookingId) async {
    final response = await _send('POST', [
      'bookings',
      bookingId,
      'cancel',
    ], authenticated: true);
    return _parseObject(response);
  }

  /// «Я оплатил»: puts the share in the payments admin's queue.
  ///
  /// [payerName] is the sender's name as the player's bank shows it, which
  /// is what the admin looks for in the statement.
  Future<ApiJsonObject> claimSharePaid(
    String bookingId,
    String shareId, {
    String? payerName,
  }) async {
    final response = await _send(
      'POST',
      ['bookings', bookingId, 'shares', shareId, 'claim'],
      authenticated: true,
      body: {'payer_name': ?payerName},
    );
    return _parseObject(response);
  }

  /// Gives back a share nobody has paid for, so someone else can take it.
  Future<ApiJsonObject> releaseShare(String bookingId, String shareId) async {
    final response = await _send('POST', [
      'bookings',
      bookingId,
      'shares',
      shareId,
      'release',
    ], authenticated: true);
    return _parseObject(response);
  }

  Future<ApiJsonObject> refuseShare(String bookingId, String shareId) async =>
      _parseObject(
        await _send('POST', [
          'bookings',
          bookingId,
          'shares',
          shareId,
          'refuse',
        ], authenticated: true),
      );

  /// Where the money for a share goes: the SBP link and the QR to show.
  Future<ApiJsonObject> getPaymentInfo() async {
    final response = await _send('GET', const [
      'payment-info',
    ], authenticated: true);
    return _parseObject(response);
  }

  /// The payments admin's lists: the queue to check, or the refunds to make.
  Future<ApiJsonList> listAdminShares({required String status}) async {
    final response = await _send(
      'GET',
      const ['admin', 'shares'],
      query: {'status': status},
      authenticated: true,
    );
    return _parseObjectList(response);
  }

  Future<ApiJsonObject> confirmShare(String shareId) async {
    final response = await _send('POST', [
      'admin',
      'shares',
      shareId,
      'confirm',
    ], authenticated: true);
    return _parseObject(response);
  }

  Future<ApiJsonObject> rejectShare(String shareId, {String? note}) async {
    final response = await _send(
      'POST',
      ['admin', 'shares', shareId, 'reject'],
      authenticated: true,
      body: {'note': ?note},
    );
    return _parseObject(response);
  }

  Future<ApiJsonObject> markShareRefunded(
    String shareId, {
    String? note,
  }) async {
    final response = await _send(
      'POST',
      ['admin', 'shares', shareId, 'refunded'],
      authenticated: true,
      body: {'note': ?note},
    );
    return _parseObject(response);
  }

  /// Deletes the account. The server answers with no body.
  Future<void> deleteMe() async {
    await _send('DELETE', const ['me'], authenticated: true);
  }

  /// The reader's notices, newest first. A server without them yet answers
  /// 404, which the controller reads as «none».
  Future<ApiJsonList> listNotifications() async {
    final response = await _send('GET', const [
      'notifications',
    ], authenticated: true);
    return _parseObjectList(response);
  }

  Future<void> markNotificationsRead() async {
    await _send('POST', const [
      'notifications',
      'read-all',
    ], authenticated: true);
  }

  Future<ApiJsonList> listGames({
    String? sportId,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? gameType,
    String? genderFilter,
    bool availableOnly = true,
    bool includeMyHistory = false,
  }) async {
    final response = await _send(
      'GET',
      const ['games'],
      query: {
        'sport_id': sportId,
        'date_from': dateFrom == null ? null : _dateOnly(dateFrom),
        'date_to': dateTo == null ? null : _dateOnly(dateTo),
        'type': gameType,
        'gender_filter': genderFilter,
        'available_only': '$availableOnly',
        if (includeMyHistory) 'include_my_history': 'true',
      },
      authenticated: includeMyHistory || isAuthenticated,
    );
    return _parseObjectList(response);
  }

  Future<ApiJsonObject> getGame(String gameId) async {
    final response = await _send('GET', [
      'games',
      gameId,
    ], authenticated: isAuthenticated);
    return _parseObject(response);
  }

  Future<ApiJsonObject> createGame({
    required String sportId,
    required String venueId,
    required DateTime startsAt,
    required int durationMinutes,
    required int capacity,
    required String gameType,
    String genderFilter = 'any',
    String payment = 'shares',
  }) async {
    final response = await _send(
      'POST',
      const ['games'],
      authenticated: true,
      body: {
        'sport_id': sportId,
        'venue_id': venueId,
        'starts_at': startsAt.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'capacity': capacity,
        'type': gameType,
        'gender_filter': genderFilter,
        'payment': payment,
      },
    );
    return _parseObject(response);
  }

  Future<ApiJsonObject> joinGame(String gameId, {String? inviteToken}) async {
    final response = await _send(
      'POST',
      ['games', gameId, 'join'],
      authenticated: true,
      body: {'invite_token': ?inviteToken},
    );
    return _parseObject(response);
  }

  /// Gives a place back. The counterpart of [joinGame]: pickup games lose
  /// players as readily as they gain them, and a player with no way out is
  /// a place nobody else can take.
  Future<ApiJsonObject> leaveGame(String gameId) async {
    final response = await _send('POST', [
      'games',
      gameId,
      'leave',
    ], authenticated: true);
    return _parseObject(response);
  }

  Future<ApiJsonObject> approveGameParticipant(
    String gameId,
    String participantId,
  ) async {
    final response = await _send('POST', [
      'games',
      gameId,
      'participants',
      participantId,
      'approve',
    ], authenticated: true);
    return _parseObject(response);
  }

  Future<ApiJsonObject> rejectGameParticipant(
    String gameId,
    String participantId,
  ) async {
    final response = await _send('POST', [
      'games',
      gameId,
      'participants',
      participantId,
      'reject',
    ], authenticated: true);
    return _parseObject(response);
  }

  void close() {
    if (_isClosed) {
      return;
    }
    _isClosed = true;
    _tokenGeneration++;
    _sessionGeneration++;
    _refreshInFlight = null;
    _refreshGeneration = null;
    _httpClient.close();
  }

  Future<ApiTokenPair> _performRefresh(int generation) async {
    final refreshToken = _tokens?.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiException(
        kind: ApiExceptionKind.authentication,
        message: 'No refresh token is available',
        statusCode: 401,
      );
    }

    try {
      final response = await _send(
        'POST',
        const ['auth', 'refresh'],
        body: {'refresh_token': refreshToken},
        retryAfterUnauthorized: false,
      );
      final pair = _parseTokenPair(response);
      if (generation != _tokenGeneration) {
        throw _supersededAuthentication();
      }
      _replaceTokens(pair, refreshed: true);
      // Keep concurrent requests on the same rotation until it is durable.
      generation = _tokenGeneration;
      _refreshGeneration = generation;
      await tokensPersisted;
      if (generation != _tokenGeneration) {
        throw _supersededAuthentication();
      }
      return pair;
    } on ApiException catch (error) {
      if (generation != _tokenGeneration) {
        throw _supersededAuthentication();
      }
      if (error.isUnauthorized) {
        _replaceTokens(null);
        await tokensPersisted;
      }
      rethrow;
    }
  }

  Future<http.Response> _send(
    String method,
    List<String> pathSegments, {
    Map<String, String?> query = const {},
    Map<String, Object?>? body,
    bool authenticated = false,
    bool retryAfterUnauthorized = true,
  }) async {
    _ensureOpen();
    final uri = _buildUri(pathSegments, query);
    final request = http.Request(method, uri);
    final requestSessionGeneration = _sessionGeneration;
    final requestTokenGeneration = _tokenGeneration;
    request.headers.addAll(_defaultHeaders);
    request.headers['Accept'] = 'application/json';

    if (authenticated) {
      final accessToken = _tokens?.accessToken;
      if (accessToken == null || accessToken.isEmpty) {
        throw ApiException(
          kind: ApiExceptionKind.authentication,
          message: 'Authentication is required',
          statusCode: 401,
          uri: uri,
        );
      }
      request.headers['Authorization'] = 'Bearer $accessToken';
    }

    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    late http.Response response;
    try {
      final streamed = await _httpClient.send(request).timeout(requestTimeout);
      response = await http.Response.fromStream(
        streamed,
      ).timeout(requestTimeout);
    } on TimeoutException catch (error) {
      throw ApiException(
        kind: ApiExceptionKind.network,
        message: 'The API request timed out',
        uri: uri,
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        kind: ApiExceptionKind.network,
        message: error.message,
        uri: uri,
        cause: error,
      );
    }

    if (response.statusCode == 401 &&
        authenticated &&
        requestSessionGeneration != _sessionGeneration) {
      throw _supersededAuthentication(uri: uri);
    }
    if (response.statusCode == 401 &&
        authenticated &&
        retryAfterUnauthorized &&
        _tokens?.refreshToken.isNotEmpty == true) {
      // Another request may already have rotated this session's credentials.
      if (requestTokenGeneration == _tokenGeneration) {
        await refreshTokens();
      }
      if (requestSessionGeneration != _sessionGeneration) {
        throw _supersededAuthentication(uri: uri);
      }
      return _send(
        method,
        pathSegments,
        query: query,
        body: body,
        authenticated: true,
        retryAfterUnauthorized: false,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _errorFromResponse(response, uri);
    }
    return response;
  }

  ApiTokenPair _parseTokenPair(http.Response response) {
    final object = _parseObject(response);
    try {
      return ApiTokenPair.fromJson(object);
    } on FormatException catch (error) {
      throw _invalidResponse(
        response,
        message: 'The API returned an invalid token payload: ${error.message}',
        cause: error,
      );
    }
  }

  ApiJsonObject _parseObject(http.Response response) {
    final decoded = _decodeSuccess(response);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw _invalidResponse(
      response,
      message: 'Expected a JSON object from the API',
      details: decoded,
    );
  }

  ApiJsonList _parseObjectList(http.Response response) {
    final decoded = _decodeSuccess(response);
    if (decoded is! List<dynamic>) {
      throw _invalidResponse(
        response,
        message: 'Expected a JSON array from the API',
        details: decoded,
      );
    }

    final result = <ApiJsonObject>[];
    for (var index = 0; index < decoded.length; index++) {
      final item = decoded[index];
      if (item is! Map<String, dynamic>) {
        throw _invalidResponse(
          response,
          message: 'Expected a JSON object at array index $index',
          details: item,
        );
      }
      result.add(item);
    }
    return result;
  }

  Object? _decodeSuccess(http.Response response) {
    final body = _responseText(response);
    if (body.trim().isEmpty) {
      throw _invalidResponse(
        response,
        message: 'The API returned an empty response',
      );
    }
    try {
      return jsonDecode(body);
    } on FormatException catch (error) {
      throw _invalidResponse(
        response,
        message: 'The API returned invalid JSON',
        cause: error,
      );
    }
  }

  ApiException _invalidResponse(
    http.Response response, {
    required String message,
    Object? details,
    Object? cause,
  }) {
    return ApiException(
      kind: ApiExceptionKind.invalidResponse,
      message: message,
      statusCode: response.statusCode,
      details: details,
      uri: response.request?.url,
      responseBody: _responseText(response),
      cause: cause,
    );
  }

  ApiException _errorFromResponse(http.Response response, Uri uri) {
    final body = _responseText(response);
    Object? decoded;
    if (body.trim().isNotEmpty) {
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        decoded = null;
      }
    }

    Object? details = decoded;
    String? message;
    if (decoded is Map<String, dynamic>) {
      details = decoded['detail'] ?? decoded;
      final detail = decoded['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        message = detail;
      } else {
        final apiMessage = decoded['message'];
        if (apiMessage is String && apiMessage.trim().isNotEmpty) {
          message = apiMessage;
        }
      }
    }

    return ApiException(
      kind: response.statusCode == 401
          ? ApiExceptionKind.authentication
          : ApiExceptionKind.http,
      message: message ?? 'API request failed',
      statusCode: response.statusCode,
      details: details,
      uri: uri,
      responseBody: body,
    );
  }

  Uri _buildUri(
    List<String> pathSegments,
    Map<String, String?> queryParameters,
  ) {
    final baseSegments = _baseUri.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList(growable: true);
    baseSegments.addAll(pathSegments);

    final query = <String, String>{
      for (final entry in queryParameters.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
    return _baseUri.replace(
      pathSegments: baseSegments,
      queryParameters: query.isEmpty ? null : query,
    );
  }

  void _replaceTokens(ApiTokenPair? tokens, {bool refreshed = false}) {
    _tokenGeneration++;
    if (!refreshed) {
      _sessionGeneration++;
      _refreshInFlight = null;
      _refreshGeneration = null;
    }
    _tokens = tokens;
    final listeners = [?onTokensChanged, ..._tokenListeners];
    // A slow write must finish before a rotation or logout can replace it.
    // Recover the queue after failures so the next sign-in can retry storage.
    _tokensPersisted = tokensPersisted
        .then<void>((_) {}, onError: (Object error, StackTrace stack) {})
        .then((_) async {
          for (final listener in listeners) {
            await listener(tokens);
          }
        });
    // Synchronous setTokens/clearTokens callers may not await persistence.
    // The original future still exposes failures to authentication callers.
    _tokensPersisted!.ignore();
  }

  ApiException _supersededAuthentication({Uri? uri}) => ApiException(
    kind: ApiExceptionKind.authentication,
    message: 'Authentication request was superseded',
    statusCode: 401,
    uri: uri,
  );

  void _ensureOpen() {
    if (_isClosed) {
      throw StateError('SportVenueApiClient has been closed');
    }
  }
}

Uri _parseBaseUrl(String value) {
  final normalized = _withoutTrailingSlashes(value.trim());
  final uri = Uri.tryParse(normalized);
  if (uri == null ||
      !uri.hasScheme ||
      !uri.hasAuthority ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.query.isNotEmpty ||
      uri.fragment.isNotEmpty) {
    throw ArgumentError.value(
      value,
      'baseUrl',
      'Must be an absolute HTTP(S) URL without a query or fragment',
    );
  }
  return uri;
}

String _withoutTrailingSlashes(String value) {
  return value.replaceFirst(RegExp(r'/+$'), '');
}

String _requiredString(ApiJsonObject json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('$key must be a non-empty string');
  }
  return value;
}

String _dateOnly(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String _responseText(http.Response response) {
  try {
    return utf8.decode(response.bodyBytes);
  } on FormatException {
    return response.body;
  }
}
