import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mynet_staff/api/staff_api.dart';

/// Answers every address and keeps the requests.
class _AnyHost implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromBytes([1], 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('the login token and file addresses', () {
    Future<RequestOptions> load(
      String url, {
      String server = 'https://erp.test',
    }) async {
      final adapter = _AnyHost();
      final dio = Dio(BaseOptions(baseUrl: '$server/api/staff/v1'))
        ..httpClientAdapter = adapter;
      final api = StaffApi(dio: dio)..token = 'tok';
      expect(await api.authorizedBytes(url), [1]);
      return adapter.requests.single;
    }

    for (final (url, requested) in [
      ('https://erp.test/storage/a.png', 'https://erp.test/storage/a.png'),
      ('https://erp.test:443/a.png?x=1', 'https://erp.test/a.png?x=1'),
      ('HTTPS://ERP.Test/a.png', 'https://erp.test/a.png'),
      ('/storage/a.png', 'https://erp.test/storage/a.png'),
      ('storage/a.png', 'https://erp.test/storage/a.png'),
    ]) {
      test('sent to the ERP: $url', () async {
        final request = await load(url);
        expect(request.uri.toString(), requested);
        expect(request.headers['Authorization'], 'Bearer tok');
      });
    }

    for (final url in [
      'https://files.example.com/a.png',
      'https://erp.test.evil.example/a.png',
      'https://sub.erp.test/a.png',
      'https://erp.test@evil.example/a.png',
      'https://user@erp.test/a.png',
      'http://erp.test/a.png',
      'http://erp.test:443/a.png',
      'https://erp.test:8443/a.png',
      '//evil.example/a.png',
    ]) {
      test('not sent, still loaded: $url', () async {
        final request = await load(url);
        expect(request.headers.keys, isNot(contains('Authorization')));
        expect(request.uri.host, Uri.parse(url).host);
      });
    }

    test('an ERP on its own port and folder', () async {
      const server = 'https://erp.test:8443/erp';
      for (final url in ['$server/a.png', '/a.png']) {
        final request = await load(url, server: server);
        expect(request.uri.toString(), '$server/a.png');
        expect(request.headers['Authorization'], 'Bearer tok');
      }
      final other = await load('https://erp.test/a.png', server: server);
      expect(other.headers.keys, isNot(contains('Authorization')));
    });

    test('an address that cannot be read is an ApiException', () async {
      await expectLater(
        load('https://[bad/a.png'),
        throwsA(isA<ApiException>()),
      );
    });
  });

  // Real sockets: the HTTP client follows redirects by itself, out of sight
  // of the check above.
  group('redirects', () {
    late HttpServer erp;
    late HttpServer other;
    late StaffApi api;
    final seen = <(String, String?)>[];

    void answer(HttpServer server, String name) {
      server.listen((r) async {
        seen.add((
          '$name ${r.uri.path}',
          r.headers.value(HttpHeaders.authorizationHeader),
        ));
        final target = switch (r.uri.path) {
          '/same' => '/file',
          '/port' => 'http://127.0.0.1:${other.port}/file',
          '/host' => 'http://localhost:${erp.port}/file',
          '/api/staff/v1/me' => 'http://127.0.0.1:${other.port}/me',
          _ => null,
        };
        if (target != null) {
          r.response.statusCode = HttpStatus.found;
          r.response.headers.set(HttpHeaders.locationHeader, target);
        } else {
          r.response.headers.contentType = ContentType.json;
          r.response.write(jsonEncode({'user': <String, Object?>{}}));
        }
        await r.response.close();
      });
    }

    HttpOverrides? blocked;

    setUp(() async {
      seen.clear();
      // The widget test binding answers every real call with 400.
      blocked = HttpOverrides.current;
      HttpOverrides.global = null;
      erp = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      other = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      answer(erp, 'erp');
      answer(other, 'other');
      api = StaffApi(
        dio: Dio(
          BaseOptions(baseUrl: 'http://127.0.0.1:${erp.port}/api/staff/v1'),
        ),
      )..token = 'tok';
    });

    tearDown(() async {
      HttpOverrides.global = blocked;
      await erp.close(force: true);
      await other.close(force: true);
    });

    String at(String path) => 'http://127.0.0.1:${erp.port}$path';

    test('inside the ERP keep the token', () async {
      await api.authorizedBytes(at('/same'));
      expect(seen, [('erp /same', 'Bearer tok'), ('erp /file', 'Bearer tok')]);
    });

    test('to another port lose the token', () async {
      await api.authorizedBytes(at('/port'));
      expect(seen, [('erp /port', 'Bearer tok'), ('other /file', null)]);
    });

    test('to another host lose the token', () async {
      await api.authorizedBytes(at('/host'));
      expect(seen, [('erp /host', 'Bearer tok'), ('erp /file', null)]);
    });

    test('of a normal API call lose the token too', () async {
      await api.me();
      expect(seen, [
        ('erp /api/staff/v1/me', 'Bearer tok'),
        ('other /me', null),
      ]);
    });
  });
}
