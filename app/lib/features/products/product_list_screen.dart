import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/models/product.dart';
import '../../core/services/api_client.dart';
import '../../core/services/product_service.dart';
import '../../core/widgets/auth_decoration.dart';
import '../../core/widgets/load_error.dart';
import 'product_card.dart';
import 'product_detail_screen.dart';

const _categories = ['همه', 'موبایل', 'لپ‌تاپ', 'لوازم خانگی', 'پوشاک'];

const _sortLabels = {
  '': 'پیش‌فرض',
  'price_asc': 'ارزان‌ترین',
  'price_desc': 'گران‌ترین',
  'rating': 'بالاترین امتیاز',
};

class ProductListScreen extends StatefulWidget {
  final String? initialCategory;
  final String initialQuery;

  const ProductListScreen({
    super.key,
    this.initialCategory,
    this.initialQuery = '',
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late String _category = widget.initialCategory ?? 'همه';
  late final _searchController =
      TextEditingController(text: widget.initialQuery);
  String _sort = '';

  List<Product> _products = [];
  bool _loading = true;
  String? _error;
  Timer? _debounce;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await ProductService.list(
        q: _searchController.text,
        category: _category == 'همه' ? '' : _category,
        sort: _sort,
      );
      if (!mounted || id != _requestId) return;
      setState(() {
        _products = items;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = 'مشکلی پیش آمد، دوباره تلاش کن';
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  Widget _buildBody() {
    if (_error != null) {
      return LoadError(message: _error!, onRetry: _load);
    }
    if (_loading && _products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_products.isEmpty) {
      return const Center(child: Text('محصولی پیدا نشد'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _products.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final product = _products[i];
        return ProductCard(
          product: product,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لیست محصولات')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: authDecoration(context, 'جستجو در محصولات...')
                  .copyWith(prefixIcon: const Icon(Icons.search_rounded)),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final c = _categories[i];
                return ChoiceChip(
                  label: Text(c),
                  selected: c == _category,
                  onSelected: (_) {
                    setState(() => _category = c);
                    _load();
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('مرتب‌سازی:'),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _sort,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final e in _sortLabels.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (s) {
                    setState(() => _sort = s ?? '');
                    _load();
                  },
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}