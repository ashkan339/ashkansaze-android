import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/ashkan_sazeh_app.dart';
import '../data/listing.dart';
import '../data/listings_repository.dart';
import 'listing_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final ListingsRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _sections = [
    ('املاک', Icons.apartment_rounded),
    ('خودرو', Icons.directions_car_rounded),
    ('موتورسیکلت', Icons.two_wheeler_rounded),
  ];

  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  Timer? _searchDebounce;
  String _section = _sections.first.$1;
  String _search = '';
  List<Listing> _items = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _requestVersion = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadFirstPage();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _search = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 450),
      _loadFirstPage,
    );
  }

  Future<void> _loadFirstPage() async {
    final requestVersion = ++_requestVersion;
    setState(() {
      _isLoading = true;
      _isLoadingMore = false;
      _error = null;
      _loadMoreError = null;
      _items = [];
      _currentPage = 1;
      _totalPages = 1;
    });

    try {
      final result = await widget.repository.fetchListings(
        section: _section,
        search: _search,
        page: 1,
      );
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _items = result.items;
        _currentPage = result.page;
        _totalPages = result.totalPages;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _error = error.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading ||
        _isLoadingMore ||
        _currentPage >= _totalPages ||
        _items.isEmpty) {
      return;
    }

    final requestVersion = _requestVersion;
    final nextPage = _currentPage + 1;
    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });

    try {
      final result = await widget.repository.fetchListings(
        section: _section,
        search: _search,
        page: nextPage,
      );
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _items = [..._items, ...result.items];
        _currentPage = result.page;
        _totalPages = result.totalPages;
        _isLoadingMore = false;
      });
    } on ApiException catch (error) {
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _loadMoreError = error.message;
        _isLoadingMore = false;
      });
    }
  }

  void _selectSection(String section) {
    if (section == _section) return;
    _searchDebounce?.cancel();
    _searchFocusNode.unfocus();
    setState(() => _section = section);
    _loadFirstPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildSections(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 19, 18, 10),
              child: Row(
                children: [
                  const Text(
                    'آگهی‌های سایت',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    'ashkansaze.ir',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildListings()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: const BoxDecoration(
        color: brandNavy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: brandGold,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.home_work_rounded, color: brandNavy),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اشکان سازه',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'آگهی‌های واقعی سایت',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            textInputAction: TextInputAction.search,
            onChanged: _onSearchChanged,
            onSubmitted: (value) {
              _searchDebounce?.cancel();
              _search = value;
              _loadFirstPage();
            },
            decoration: InputDecoration(
              hintText: 'جست‌وجو در عنوان و آگهی‌ها',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'پاک‌کردن جست‌وجو',
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSections() {
    return SizedBox(
      height: 94,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: _sections.length,
        separatorBuilder: (context, index) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final (section, icon) = _sections[index];
          final selected = section == _section;
          return SizedBox(
            width: 112,
            child: Material(
              color: selected ? brandGold : Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _selectSection(section),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected
                          ? brandGold
                          : const Color(0xFFE6E8EC),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: brandNavy, size: 25),
                      const SizedBox(height: 5),
                      Text(
                        section,
                        style: const TextStyle(
                          color: brandNavy,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListings() {
    if (_isLoading && _items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: brandGold),
      );
    }
    if (_error != null && _items.isEmpty) {
      return _buildMessage(
        icon: Icons.cloud_off_outlined,
        message: _error!,
        actionLabel: 'تلاش دوباره',
        onAction: _loadFirstPage,
      );
    }
    if (_items.isEmpty) {
      return _buildMessage(
        icon: Icons.search_off_rounded,
        message: 'در این دسته آگهی‌ای پیدا نشد.',
      );
    }

    final showFooter = _isLoadingMore || _loadMoreError != null;
    return RefreshIndicator(
      color: brandNavy,
      onRefresh: _loadFirstPage,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 280) {
            unawaited(_loadNextPage());
          }
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 26),
          itemCount: _items.length + (showFooter ? 1 : 0),
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index == _items.length) return _buildLoadMoreFooter();
            return _ListingCard(
              listing: _items[index],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) =>
                      ListingDetailScreen(listing: _items[index]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadMoreFooter() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return TextButton.icon(
      onPressed: _loadNextPage,
      icon: const Icon(Icons.refresh_rounded),
      label: Text(_loadMoreError ?? 'بارگذاری دوباره'),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 46, color: Colors.black38),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 10),
              TextButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing, required this.onTap});

  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: Color(0xFFE8EAEE)),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 126,
          child: Row(
            children: [
              SizedBox(
                width: 126,
                height: double.infinity,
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
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: brandNavy,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _priceLabel(listing),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: brandNavy,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.black45,
                            size: 15,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              listing.location.isEmpty
                                  ? listing.section
                                  : listing.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.visibility_outlined,
                            color: Colors.black45,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            _persianDigits('${listing.views}'),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFEDF0F4),
      child: const Icon(
        Icons.image_outlined,
        color: Colors.black38,
        size: 36,
      ),
    );
  }
}

String _priceLabel(Listing listing) {
  final parts = <String>[];
  if (listing.price.isNotEmpty) parts.add('${_formatPrice(listing.price)} تومان');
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
