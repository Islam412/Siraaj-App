import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Error thrown by the optional cross-device sync server.
class SyncException implements Exception {
  final String message;
  final int? statusCode;
  final bool network;

  const SyncException(this.message, {this.statusCode, this.network = false});

  @override
  String toString() => message;
}

/// A local mutation waiting to be pushed to the sync server.
class SyncOp {
  final String collection;
  final String op;
  final String id;
  final Map<String, dynamic>? data;

  const SyncOp({
    required this.collection,
    required this.op,
    required this.id,
    this.data,
  });

  Map<String, dynamic> toJson() => {
        'collection': collection,
        'op': op,
        'id': id,
        if (data != null) 'data': data,
      };

  factory SyncOp.fromJson(Map<String, dynamic> json) => SyncOp(
        collection: '${json['collection'] ?? ''}',
        op: '${json['op'] ?? ''}',
        id: '${json['id'] ?? ''}',
        data: json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : null,
      );
}

class SyncLoginResult {
  final String token;
  final Map<String, dynamic> user;
  final Map<String, dynamic> state;

  const SyncLoginResult({
    required this.token,
    required this.user,
    required this.state,
  });
}

/// Optional cloud/LAN sync client. Works completely offline when no URL is
/// configured or the server is unreachable; every failure is reported via
/// [SyncException] and never breaks the local app.
class SyncClient {
  static const String urlKey = 'siraaj_sync_url';
  static const String tokenKey = 'siraaj_sync_token';
  static const String outboxKey = 'siraaj_sync_outbox_v1';
  static const String revisionKey = 'siraaj_sync_revision_v1';

  final http.Client _http;

  SyncClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  String _defaultUrl() {
    const envUrl = String.fromEnvironment('SYNC_URL', defaultValue: '');
    if (envUrl.trim().isNotEmpty) return envUrl.trim();
    if (kIsWeb) {
      final base = Uri.base;
      if (base.hasScheme &&
          (base.scheme == 'http' || base.scheme == 'https') &&
          base.host.isNotEmpty) {
        return base.origin;
      }
    }
    return '';
  }

  Future<String> syncUrl() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(urlKey)) {
      return (prefs.getString(urlKey) ?? '').trim();
    }
    return _defaultUrl();
  }

  Future<void> setSyncUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = url.trim().replaceAll(RegExp(r'/+$'), '');
    await prefs.setString(urlKey, normalized);
    // Different server means the old token is not valid and the revision
    // cursor should reset. Pending ops remain queued for the new server.
    await prefs.remove(tokenKey);
    await prefs.remove(revisionKey);
  }

  Future<String?> token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Future<void> saveToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(tokenKey);
    } else {
      await prefs.setString(tokenKey, token);
    }
  }

  Future<void> clearToken() => saveToken(null);

  Future<int> lastRevision() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(revisionKey) ?? 0;
  }

  Future<void> saveRevision(int revision) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(revisionKey, revision);
  }

  Future<List<SyncOp>> pendingOps() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(outboxKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map>()
          .map((e) => SyncOp.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveOps(List<SyncOp> ops) async {
    final prefs = await SharedPreferences.getInstance();
    if (ops.isEmpty) {
      await prefs.remove(outboxKey);
    } else {
      await prefs.setString(
        outboxKey,
        jsonEncode(ops.map((e) => e.toJson()).toList()),
      );
    }
  }

  Future<void> enqueue({
    required String collection,
    required String op,
    required String id,
    Map<String, dynamic>? data,
  }) async {
    if (id.trim().isEmpty) return;
    final ops = await pendingOps();
    final next = SyncOp(collection: collection, op: op, id: id, data: data);
    // Coalesce consecutive operations on the same item (latest wins).
    final filtered = ops
        .where((e) => !(e.collection == collection && e.id == id))
        .toList()
      ..add(next);
    await _saveOps(filtered);
  }

  Future<void> removeOpsAt(Set<int> indices) async {
    final ops = await pendingOps();
    final kept = <SyncOp>[];
    for (var i = 0; i < ops.length; i++) {
      if (!indices.contains(i)) kept.add(ops[i]);
    }
    await _saveOps(kept);
  }

  Future<Uri> _uri(String path) async {
    final base = await syncUrl();
    if (base.isEmpty) throw const SyncException('لم يتم ضبط عنوان المزامنة');
    return Uri.parse('$base$path');
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
    Duration timeout = const Duration(seconds: 6),
  }) async {
    final uri = await _uri(path);
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (withAuth) {
      final t = await token();
      if (t != null && t.isNotEmpty) headers['Authorization'] = 'Bearer $t';
    }
    try {
      if (method == 'GET') {
        return await _http.get(uri, headers: headers).timeout(timeout);
      }
      return await _http
          .post(uri, headers: headers, body: jsonEncode(body ?? {}))
          .timeout(timeout);
    } catch (_) {
      throw const SyncException(
        'تعذر الاتصال بخادم المزامنة. تحقق من العنوان والشبكة.',
        network: true,
      );
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map) data = Map<String, dynamic>.from(decoded);
    } catch (_) {}
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = '${data['message'] ?? data['error'] ?? 'خطأ في المزامنة (${response.statusCode})'}';
      throw SyncException(message, statusCode: response.statusCode);
    }
    return data;
  }

  Future<Map<String, dynamic>> health() async {
    final response = await _send(
      'GET',
      '/api/health',
      withAuth: false,
      timeout: const Duration(seconds: 3),
    );
    return _decode(response);
  }

  Future<void> bootstrap(Map<String, dynamic> snapshot) async {
    final response = await _send(
      'POST',
      '/api/bootstrap',
      body: {'state': snapshot},
      withAuth: false,
      timeout: const Duration(seconds: 8),
    );
    _decode(response);
  }

  Future<SyncLoginResult> login({
    required String identifier,
    required String password,
  }) async {
    final response = await _send(
      'POST',
      '/api/login',
      body: {'identifier': identifier, 'password': password},
      withAuth: false,
    );
    final data = _decode(response);
    final token = '${data['token'] ?? ''}';
    if (token.isNotEmpty) await saveToken(token);
    return SyncLoginResult(
      token: token,
      user: Map<String, dynamic>.from((data['user'] as Map?) ?? {}),
      state: Map<String, dynamic>.from((data['state'] as Map?) ?? {}),
    );
  }

  Future<SyncLoginResult> signup({
    required String username,
    required String password,
    required String displayName,
    required String email,
  }) async {
    final response = await _send(
      'POST',
      '/api/signup',
      body: {
        'username': username,
        'password': password,
        'displayName': displayName,
        'email': email,
      },
      withAuth: false,
    );
    final data = _decode(response);
    final token = '${data['token'] ?? ''}';
    if (token.isNotEmpty) await saveToken(token);
    return SyncLoginResult(
      token: token,
      user: Map<String, dynamic>.from((data['user'] as Map?) ?? {}),
      state: Map<String, dynamic>.from((data['state'] as Map?) ?? {}),
    );
  }

  Future<Map<String, dynamic>> fetchState() async {
    final response = await _send('GET', '/api/state');
    if (response.statusCode == 401) {
      await clearToken();
      // The session expired, but shared public content (announcements,
      // library, UI config) is readable without a token so this device still
      // receives admin changes immediately.
      try {
        final publicResponse = await _send(
          'GET',
          '/api/state',
          withAuth: false,
        );
        if (publicResponse.statusCode >= 200 &&
            publicResponse.statusCode < 300) {
          return _decode(publicResponse);
        }
      } catch (_) {
        // Fall through to the original session error.
      }
      final message = _decode(response);
      throw SyncException(
        '${message['message'] ?? 'انتهت جلسة المزامنة'}',
        statusCode: 401,
      );
    }
    return _decode(response);
  }

  Future<Map<String, dynamic>> pushOps(List<SyncOp> ops) async {
    final response = await _send(
      'POST',
      '/api/ops',
      body: {'ops': ops.map((e) => e.toJson()).toList()},
      timeout: const Duration(seconds: 10),
    );
    if (response.statusCode == 401) {
      await clearToken();
    }
    return _decode(response);
  }
}
