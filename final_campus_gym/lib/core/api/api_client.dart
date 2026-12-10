import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// The only class that knows about HTTP: URIs, headers, status codes, JSON
/// bodies, sockets and timeouts. Everything above it sees decoded JSON or an
/// [ApiException] — never an http.Response, never a SocketException.
///
/// One instance per host. Only clients built with a [SecureStore] send the
/// Authorization header, so the token never leaks to a third-party host.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    SecureStore? store,
    this.timeout = const Duration(seconds: 10),
    this.secure = true,
  }) : _store = store;

  final http.Client _client;
  final SecureStore? _store;
  final String host;

  /// The one place the timeout lives (defence task 3).
  final Duration timeout;

  /// false only for a local mock server (json-server) in a debug build:
  /// `Env` refuses plain http in release, and the debug manifest allows
  /// cleartext for the local hosts only.
  final bool secure;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query, expect: const {200});

  Future<Object?> post(
    String path,
    Object body, {
    Set<int> expect = const {201},
  }) => _send('POST', path, body: body, expect: expect);

  Future<Object?> put(String path, Object body) =>
      _send('PUT', path, body: body, expect: const {200});

  Future<void> delete(String path) =>
      _send('DELETE', path, expect: const {200, 204});

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    required Set<int> expect,
  }) async {
    final uri = secure
        ? Uri.https(host, path, query)
        : Uri.http(host, path, query);
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(hasBody: body != null));
    if (body != null) request.body = jsonEncode(body);

    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException {
      _log(method, uri, 'no connection', watch);
      throw const NoConnectionException();
    } on http.ClientException {
      _log(method, uri, 'no connection', watch);
      throw const NoConnectionException();
    } on TimeoutException {
      _log(method, uri, 'timeout', watch);
      throw const NoConnectionException('timeout');
    }
    _log(method, uri, '${response.statusCode}', watch);
    _check(response, expect);
    return _decode(response);
  }

  Future<Map<String, String>> _headers({required bool hasBody}) async {
    final token = await _store?.readToken();
    return {
      'Accept': 'application/json',
      if (hasBody) 'Content-Type': 'application/json; charset=utf-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  void _check(http.Response response, Set<int> expect) {
    final code = response.statusCode;
    if (expect.contains(code)) return;
    if (code == 401 || code == 403) throw const UnauthorizedException();
    if (code == 404) throw NotFoundException('${response.request?.url.path}');
    if (code >= 500) throw ServerException(code);
    if (code >= 400) throw ClientErrorException(code, _serverMessage(response));
    throw BadResponseException('expected $expect, got $code');
  }

  /// dummyjson / MockAPI put the reason into {"message": "..."}.
  String _serverMessage(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body case {'message': final String message}) return message;
    } on FormatException {
      // Not JSON: fall through to the generic text below.
    }
    return 'request rejected (${response.statusCode})';
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null; // 204 No Content
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('body is not JSON');
    }
  }

  /// Debug only; release builds log nothing. Path, never the query or
  /// headers, so neither the token nor a search term ends up in a log (R11).
  void _log(String method, Uri uri, String outcome, Stopwatch watch) {
    if (!kDebugMode) return;
    log(
      '$method ${uri.host}${uri.path} → $outcome '
      'in ${watch.elapsedMilliseconds} ms',
      name: 'api',
    );
  }
}
