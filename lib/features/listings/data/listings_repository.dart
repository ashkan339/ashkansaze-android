import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'listing.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ListingsRepository {
  ListingsRepository({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl =
      'https://ashkansaze.ir/wp-json/asz-mobile/v1/listings';
  static const pageSize = 20;

  final http.Client _client;

  Future<ListingsPage> fetchListings({
    required String section,
    required int page,
    String search = '',
  }) async {
    final query = <String, String>{
      'section': section,
      'page': '$page',
      'per_page': '$pageSize',
      if (search.trim().isNotEmpty) 'search': search.trim(),
    };
    final uri = Uri.parse(_baseUrl).replace(queryParameters: query);

    late final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const ApiException('پاسخ سایت بیش از حد طول کشید. دوباره تلاش کنید.');
    } on SocketException {
      throw const ApiException('اتصال اینترنت برقرار نیست.');
    } on http.ClientException {
      throw const ApiException('ارتباط با سایت برقرار نشد.');
    }

    if (response.statusCode != 200) {
      throw ApiException('دریافت آگهی‌ها ناموفق بود (${response.statusCode}).');
    }

    late final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('پاسخ سایت قابل خواندن نیست.');
    }

    if (decoded is! Map) {
      throw const ApiException('ساختار پاسخ فهرست آگهی‌ها معتبر نیست.');
    }

    try {
      return ListingsPage.fromJson(Map<String, dynamic>.from(decoded));
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }
}
