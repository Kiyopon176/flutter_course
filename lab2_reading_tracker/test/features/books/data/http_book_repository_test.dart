import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/data/books_cache.dart';
import 'package:reading_tracker/features/books/data/http_book_repository.dart';
import 'package:reading_tracker/features/books/models/book_subject.dart';

import '../models/book_test.dart' show duneJson;

void main() {
  late Directory dir;
  var online = true;
  http.Request? lastRequest;
  late HttpBookRepository repository;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('books_cache_test');
    online = true;
    final client = MockClient((request) async {
      lastRequest = request;
      if (!online) throw const SocketException('offline');
      return http.Response(
        jsonEncode({
          'numFound': 1,
          'docs': [duneJson],
        }),
        200,
      );
    });
    repository = HttpBookRepository(
      ApiClient(client, host: 'openlibrary.org'),
      BooksCache(dir),
    );
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('searches through the API query, not by fetching everything', () async {
    await repository.search(
      query: ' dune ',
      subject: BookSubject.scienceFiction,
    );
    final params = lastRequest?.url.queryParameters ?? const {};
    expect(lastRequest?.url.path, '/search.json');
    expect(params['q'], 'dune');
    expect(params['subject'], 'science_fiction');
    expect(params['limit'], '30');
  });

  test('offline with a cache → the cached list, flagged stale', () async {
    final fresh = await repository.search(
      query: '',
      subject: BookSubject.fiction,
    );
    expect(fresh.fromCache, isFalse);

    online = false;
    final stale = await repository.search(
      query: '',
      subject: BookSubject.fiction,
    );
    expect(stale.fromCache, isTrue);
    expect(stale.savedAt, isNotNull);
    expect(stale.items.single.title, 'Dune');
  });

  test('offline with no cache → NoConnectionException (honest view)', () {
    online = false;
    expect(
      repository.search(query: '', subject: BookSubject.fiction),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('a wrong type → BadResponseException with resource and field', () {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'docs': [
            {...duneJson, 'title': 42},
          ],
        }),
        200,
      ),
    );
    final broken = HttpBookRepository(
      ApiClient(client, host: 'openlibrary.org'),
      BooksCache(dir),
    );
    expect(
      broken.search(query: '', subject: BookSubject.fiction),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          'books[0].title: expected String, got int',
        ),
      ),
    );
  });
}
