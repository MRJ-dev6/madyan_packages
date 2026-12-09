import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/notification_item.dart';
import 'notifications_source.dart';

/// Thrown when the server answers with an error status.
class NotificationsException implements Exception {
  const NotificationsException(this.statusCode, [this.body = '']);

  final int statusCode;
  final String body;

  @override
  String toString() => 'NotificationsException($statusCode)';
}

/// Thrown when there is no access token: the caller is signed out.
class NotificationsAuthRequired implements Exception {
  const NotificationsAuthRequired();

  @override
  String toString() => 'NotificationsAuthRequired';
}

/// Reads a per-user notifications table over Supabase's REST API.
///
/// The table shape and the `claim` function are documented in the README; the
/// source only assumes those column names. Row-level security scopes every
/// query to the signed-in user, so no `user_id` filter is sent.
class SupabaseRestNotificationsSource implements NotificationsSource {
  SupabaseRestNotificationsSource({
    required http.Client client,
    required String baseUrl,
    required String apiKey,
    required Future<String?> Function() accessToken,
    this.table = 'notifications',
    this.claimFunction = 'claim_notifications',
    this.id = 'server',
  })  : _client = client,
        _base = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _apiKey = apiKey,
        _token = accessToken;

  final http.Client _client;
  final String _base;
  final String _apiKey;
  final Future<String?> Function() _token;
  final String table;
  final String claimFunction;

  @override
  final String id;

  Future<Map<String, String>> _headers({bool json = false}) async {
    final token = await _token();
    if (token == null) throw const NotificationsAuthRequired();
    return {
      'apikey': _apiKey,
      'Authorization': 'Bearer $token',
      if (json) 'Content-Type': 'application/json',
    };
  }

  @override
  Future<void> sync() async {
    final r = await _client.post(
      Uri.parse('$_base/rest/v1/rpc/$claimFunction'),
      headers: await _headers(json: true),
      body: '{}',
    );
    if (r.statusCode >= 400) {
      throw NotificationsException(r.statusCode, r.body);
    }
  }

  @override
  Future<List<NotificationItem>> fetch({int limit = 50}) async {
    final uri = Uri.parse(
      '$_base/rest/v1/$table'
      '?select=id,kind,title,body,ref_id,read_at,created_at'
      '&order=created_at.desc&limit=$limit',
    );
    final r = await _client.get(uri, headers: await _headers());
    if (r.statusCode >= 400) {
      throw NotificationsException(r.statusCode, r.body);
    }
    final rows = jsonDecode(utf8.decode(r.bodyBytes)) as List;
    return [
      for (final row in rows)
        NotificationItem.fromJson(row as Map<String, dynamic>, source: id),
    ];
  }

  @override
  Future<void> markAllRead() async {
    final uri = Uri.parse('$_base/rest/v1/$table?read_at=is.null');
    final r = await _client.patch(
      uri,
      headers: {...await _headers(json: true), 'Prefer': 'return=minimal'},
      body: jsonEncode({'read_at': DateTime.now().toUtc().toIso8601String()}),
    );
    if (r.statusCode >= 400) {
      throw NotificationsException(r.statusCode, r.body);
    }
  }
}
