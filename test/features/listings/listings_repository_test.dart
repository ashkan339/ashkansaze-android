import 'dart:convert';

import 'package:ashkansaze/features/listings/data/listing.dart';
import 'package:ashkansaze/features/listings/data/listings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('Listing.fromJson', () {
    test('parses the live listing fields and a missing image', () {
      final listing = Listing.fromJson(_listingJson(image: false));

      expect(listing.id, 856);
      expect(listing.title, 'آگهی واقعی');
      expect(listing.section, 'املاک');
      expect(listing.imageUrl, isNull);
      expect(listing.views, 4);
    });

    test('rejects an invalid image value instead of inventing a URL', () {
      expect(
        () => Listing.fromJson(_listingJson(image: 42)),
        throwsFormatException,
      );
    });
  });

  test('requests the documented query and parses the documented envelope', () async {
    late Uri requestedUri;
    final client = MockClient((request) async {
      requestedUri = request.url;
      return http.Response(
        jsonEncode({
          'items': [_listingJson(image: false)],
          'total': 1,
          'page': 2,
          'total_pages': 2,
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final repository = ListingsRepository(client: client);

    final result = await repository.fetchListings(
      section: 'خودرو',
      search: '  جست‌وجو  ',
      page: 2,
    );

    expect(requestedUri.path, '/wp-json/asz-mobile/v1/listings');
    expect(requestedUri.queryParameters, {
      'section': 'خودرو',
      'search': 'جست‌وجو',
      'page': '2',
      'per_page': '20',
    });
    expect(result.total, 1);
    expect(result.page, 2);
    expect(result.totalPages, 2);
    expect(result.items.single.views, 4);
    client.close();
  });

  test('surfaces an HTTP failure', () async {
    final client = MockClient(
      (request) async => http.Response('unavailable', 503),
    );
    final repository = ListingsRepository(client: client);

    await expectLater(
      repository.fetchListings(section: 'املاک', page: 1),
      throwsA(isA<ApiException>()),
    );
    client.close();
  });
}

Map<String, dynamic> _listingJson({required Object image}) => {
      'id': 856,
      'title': 'آگهی واقعی',
      'excerpt': '',
      'content': '',
      'url': 'https://ashkansaze.ir/listing/',
      'image': image,
      'section': 'املاک',
      'deal': 'فروش',
      'kind': 'آپارتمان',
      'area': '130',
      'location': 'بندرعباس',
      'price': '12500000000',
      'deposit': '',
      'rent': '',
      'phone': '09120000000',
      'featured': false,
      'views': 4,
    };
