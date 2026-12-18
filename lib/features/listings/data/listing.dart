class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.section,
    required this.featured,
    required this.views,
    this.excerpt = '',
    this.content = '',
    this.url,
    this.imageUrl,
    this.deal = '',
    this.kind = '',
    this.area = '',
    this.location = '',
    this.price = '',
    this.deposit = '',
    this.rent = '',
    this.phone = '',
  });

  final int id;
  final String title;
  final String section;
  final bool featured;
  final int views;
  final String excerpt;
  final String content;
  final String? url;
  final String? imageUrl;
  final String deal;
  final String kind;
  final String area;
  final String location;
  final String price;
  final String deposit;
  final String rent;
  final String phone;

  factory Listing.fromJson(Map<String, dynamic> json) {
    final image = json['image'];
    String? imageUrl;
    if (image is String && image.isNotEmpty) {
      final uri = Uri.tryParse(image);
      if (uri == null ||
          !uri.hasAuthority ||
          !const {'http', 'https'}.contains(uri.scheme)) {
        throw const FormatException('نشانی تصویر آگهی معتبر نیست.');
      }
      imageUrl = image;
    } else if (image != null && image != false && image != '') {
      throw const FormatException('ساختار تصویر آگهی معتبر نیست.');
    }

    return Listing(
      id: _requiredInt(json, 'id'),
      title: _requiredString(json, 'title'),
      section: _requiredString(json, 'section'),
      featured: _requiredBool(json, 'featured'),
      views: _requiredInt(json, 'views'),
      excerpt: _optionalString(json, 'excerpt'),
      content: _optionalString(json, 'content'),
      url: _optionalString(json, 'url'),
      imageUrl: imageUrl,
      deal: _optionalString(json, 'deal'),
      kind: _optionalString(json, 'kind'),
      area: _optionalString(json, 'area'),
      location: _optionalString(json, 'location'),
      price: _optionalString(json, 'price'),
      deposit: _optionalString(json, 'deposit'),
      rent: _optionalString(json, 'rent'),
      phone: _optionalString(json, 'phone'),
    );
  }

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;
    throw FormatException('فیلد $key در پاسخ آگهی معتبر نیست.');
  }

  static bool _requiredBool(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is bool) return value;
    throw FormatException('فیلد $key در پاسخ آگهی معتبر نیست.');
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String) return value;
    throw FormatException('فیلد $key در پاسخ آگهی معتبر نیست.');
  }

  static String _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return '';
    if (value is String) return value;
    throw FormatException('فیلد $key در پاسخ آگهی معتبر نیست.');
  }
}

class ListingsPage {
  const ListingsPage({
    required this.items,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<Listing> items;
  final int total;
  final int page;
  final int totalPages;

  factory ListingsPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List) {
      throw const FormatException('فهرست آگهی‌ها در پاسخ سرویس وجود ندارد.');
    }

    final items = <Listing>[];
    for (final item in rawItems) {
      if (item is! Map) {
        throw const FormatException('ساختار یکی از آگهی‌ها معتبر نیست.');
      }
      items.add(Listing.fromJson(Map<String, dynamic>.from(item)));
    }

    return ListingsPage(
      items: List.unmodifiable(items),
      total: _requiredInt(json, 'total'),
      page: _requiredInt(json, 'page'),
      totalPages: _requiredInt(json, 'total_pages'),
    );
  }

  static int _requiredInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;
    throw FormatException('فیلد $key در پاسخ فهرست معتبر نیست.');
  }
}
