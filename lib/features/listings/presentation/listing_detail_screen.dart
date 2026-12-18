import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/ashkan_sazeh_app.dart';
import '../data/listing.dart';

class ListingDetailScreen extends StatelessWidget {
  const ListingDetailScreen({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final websiteUri = _webUri(listing.url);
    return Scaffold(
      appBar: AppBar(title: const Text('جزئیات آگهی')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          SizedBox(
            height: 270,
            child: listing.imageUrl == null
                ? _imagePlaceholder()
                : Hero(
                    tag: 'listing-image-${listing.id}',
                    child: CachedNetworkImage(
                      imageUrl: listing.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _imagePlaceholder(),
                      errorWidget: (context, url, error) =>
                          _imagePlaceholder(),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 19, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listing.title,
                  style: const TextStyle(
                    color: brandNavy,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _priceLabel(listing),
                  style: const TextStyle(
                    color: brandNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoChip(label: listing.section),
                    if (listing.deal.isNotEmpty) _InfoChip(label: listing.deal),
                    if (listing.kind.isNotEmpty) _InfoChip(label: listing.kind),
                    if (listing.area.isNotEmpty)
                      _InfoChip(label: '${_persianDigits(listing.area)} متر'),
                  ],
                ),
                if (listing.location.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'موقعیت',
                    value: listing.location,
                  ),
                ],
                const SizedBox(height: 10),
                _DetailRow(
                  icon: Icons.visibility_outlined,
                  label: 'بازدید',
                  value: _persianDigits('${listing.views}'),
                ),
                if (listing.excerpt.isNotEmpty ||
                    listing.content.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  const Text(
                    'توضیحات آگهی',
                    style: TextStyle(
                      color: brandNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    listing.content.isNotEmpty
                        ? listing.content
                        : listing.excerpt,
                    style: const TextStyle(
                      height: 1.8,
                      color: Color(0xFF434A54),
                    ),
                  ),
                ],
                if (listing.phone.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: brandGold,
                        foregroundColor: brandNavy,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _callSeller(context),
                      icon: const Icon(Icons.call_rounded),
                      label: const Text(
                        'تماس با آگهی‌دهنده',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
                if (websiteUri != null) ...[
                  const SizedBox(height: 9),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _openWebsite(context, websiteUri),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('مشاهدهٔ آگهی در وب‌سایت'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callSeller(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: listing.phone);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showMessage(context, 'امکان بازکردن شماره‌گیر وجود ندارد.');
      }
    } on PlatformException {
      if (context.mounted) {
        _showMessage(context, 'بازکردن شماره‌گیر با خطا روبه‌رو شد.');
      }
    }
  }

  Future<void> _openWebsite(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showMessage(context, 'بازکردن صفحهٔ سایت ممکن نشد.');
      }
    } on PlatformException {
      if (context.mounted) {
        _showMessage(context, 'بازکردن صفحهٔ سایت با خطا روبه‌رو شد.');
      }
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFEDF0F4),
      child: const Center(
        child: Icon(Icons.image_outlined, color: Colors.black38, size: 54),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: const Color(0xFFF0F2F5),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: brandNavy),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: Colors.black54)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: brandNavy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

Uri? _webUri(String? value) {
  if (value == null || value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri == null ||
      !uri.hasAuthority ||
      !const {'http', 'https'}.contains(uri.scheme)) {
    return null;
  }
  return uri;
}

String _priceLabel(Listing listing) {
  final parts = <String>[];
  if (listing.price.isNotEmpty) {
    parts.add('${_formatPrice(listing.price)} تومان');
  }
  if (listing.deposit.isNotEmpty) {
    parts.add('ودیعه ${_formatPrice(listing.deposit)} تومان');
  }
  if (listing.rent.isNotEmpty) {
    parts.add('اجاره ${_formatPrice(listing.rent)} تومان');
  }
  return parts.isEmpty ? 'قیمت اعلام نشده' : parts.join('، ');
}

String _formatPrice(String value) {
  final number = int.tryParse(value);
  if (number == null) return _persianDigits(value);
  final grouped = number.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => ',',
      );
  return _persianDigits(grouped);
}

String _persianDigits(String value) {
  const latin = '0123456789';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  return value.replaceAllMapped(
    RegExp('[0-9]'),
    (match) => persian[latin.indexOf(match.group(0)!)],
  );
}
