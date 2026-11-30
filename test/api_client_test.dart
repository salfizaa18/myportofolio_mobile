import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://test';

  test('getEducation parses the DRF list response', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/education/');
      return http.Response(
        jsonEncode([
          {
            'id': 'abc',
            'title': 'Universitas Indonesia',
            'description': 'Sistem Informasi',
            'category': 'Kuliah',
            'category_display': 'Kuliah',
            'started_at': 2025,
            'ended_at': null,
            'star_count': 1,
            'is_starred': false,
            'starred_by_names': 'user',
          },
        ]),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final api = ApiClient(client: client, baseUrl: baseUrl);
    final items = await api.getEducation();

    expect(items.single.title, 'Universitas Indonesia');
    expect(items.single.endedAt, isNull);
    expect(items.single.period, '2025 - Present');
  });

  test('createEducation sends the token and a snake_case body', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.headers['Authorization'], 'Token secret');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['started_at'], 2021);
      expect(body['ended_at'], isNull);
      expect(body.containsKey('id'), isFalse);
      return http.Response(
        jsonEncode({
          'id': 'new-id',
          'title': 'SMA 1',
          'description': 'IPA',
          'category': 'SMA',
          'category_display': 'Sekolah Menengah Atas',
          'started_at': 2021,
          'ended_at': null,
        }),
        201,
        headers: {'content-type': 'application/json'},
      );
    });

    final api = ApiClient(client: client, baseUrl: baseUrl);
    final created = await api.createEducation(
      const Education(
        title: 'SMA 1',
        description: 'IPA',
        category: 'SMA',
        startedAt: 2021,
      ),
      token: 'secret',
    );

    expect(created.id, 'new-id');
  });

  test('a non-2xx response throws ApiException with the status code', () async {
    final client = MockClient((request) async => http.Response('nope', 401));
    final api = ApiClient(client: client, baseUrl: baseUrl);

    expect(
      () => api.createEducation(
        const Education(
          title: 'x',
          description: 'y',
          category: 'SMA',
          startedAt: 2021,
        ),
        token: 'bad',
      ),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
  });
}
