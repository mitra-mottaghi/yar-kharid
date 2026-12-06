import 'package:material_ui/material_ui.dart';
import '../../core/data/sample_products.dart';
import '../../core/models/product.dart';
import 'product_card.dart';
import 'product_detail_screen.dart';

enum _Sort { none, cheapest, expensive, topRated }

const _sortLabels = {
  _Sort.none: 'پیش‌فرض',
  _Sort.cheapest: 'ارزان‌ترین',
  _Sort.expensive: 'گران‌ترین',
  _Sort.topRated: 'بالاترین امتیاز',
};

class ProductListScreen extends StatefulWidget {
  final String? initialCategory;

  const ProductListScreen({super.key, this.initialCategory});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late String _category = widget.initialCategory ?? 'همه';
  _Sort _sort = _Sort.none;

  List<String> get _categories => [
        'همه',
        ...sampleProducts.map((p) => p.category).toSet(),
      ];

  List<Product> get _visible {
    final list = sampleProducts
        .where((p) => _category == 'همه' || p.category == _category)
        .toList();
    switch (_sort) {
      case _Sort.cheapest:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.expensive:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case _Sort.none:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final products = _visible;

    return Scaffold(
      appBar: AppBar(title: const Text('لیست محصولات')),
      body: Column(
        children: [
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
                  onSelected: (_) => setState(() => _category = c),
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
                DropdownButton<_Sort>(
                  value: _sort,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final s in _Sort.values)
                      DropdownMenuItem(value: s, child: Text(_sortLabels[s]!)),
                  ],
                  onChanged: (s) => setState(() => _sort = s ?? _Sort.none),
                ),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('محصولی پیدا نشد'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final product = products[i];
                      return ProductCard(
                        product: product,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}