import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/data/stores.dart';
import '../../core/models/product.dart';
import '../../core/state/compare.dart';
import '../../core/state/favorites.dart';
import '../../core/theme/app_colors.dart';
import '../compare/compare_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  Future<void> _openStore(BuildContext context, Store store) async {
    final ok = await launchUrl(
      Uri.parse(storeLink(product, store)),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('باز کردن لینک ممکن نشد')),
      );
    }
  }

  void _toggleCompare(BuildContext context) {
    final ok = Compare.toggle(product.id);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حداکثر ${toFa(Compare.maxItems.toString())} محصول را می‌توان مقایسه کرد',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جزئیات محصول'),
        actions: [
          IconButton(
            tooltip: 'مقایسه',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CompareScreen()),
            ),
            icon: const Icon(Icons.compare_arrows_rounded),
          ),
          ValueListenableBuilder<Set<String>>(
            valueListenable: Favorites.ids,
            builder: (context, ids, child) {
              final liked = ids.contains(product.id);
              return IconButton(
                tooltip:
                    liked ? 'حذف از علاقه‌مندی‌ها' : 'افزودن به علاقه‌مندی‌ها',
                onPressed: () => Favorites.toggle(product.id),
                icon: Icon(
                  liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: liked ? Colors.red : null,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // جای عکس محصول؛ بعداً با عکس خودت عوضش کن
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.image_rounded,
              size: 80,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 20,
                color: AppColors.orange,
              ),
              const SizedBox(width: 4),
              Text(formatRating(product.rating)),
              const SizedBox(width: 12),
              Chip(label: Text(product.category)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatPrice(product.price),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 12),
          Text(product.description),
          const SizedBox(height: 16),
          ValueListenableBuilder<List<String>>(
            valueListenable: Compare.ids,
            builder: (context, ids, child) {
              final added = ids.contains(product.id);
              return OutlinedButton.icon(
                onPressed: () => _toggleCompare(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: Icon(
                  added
                      ? Icons.check_circle_rounded
                      : Icons.compare_arrows_rounded,
                ),
                label: Text(added ? 'حذف از مقایسه' : 'افزودن به مقایسه'),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'مشخصات فنی',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                for (final e in product.specs.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.key,
                          style: const TextStyle(color: Colors.black54),
                        ),
                        Text(
                          e.value,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'خرید از فروشگاه‌ها',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < stores.length; i++) ...[
            if (i == 0)
              ElevatedButton.icon(
                onPressed: () => _openStore(context, stores[i]),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text('خرید از ${stores[i].name}'),
              )
            else
              OutlinedButton.icon(
                onPressed: () => _openStore(context, stores[i]),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text('خرید از ${stores[i].name}'),
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton(
            onPressed: () {
              // TODO: اتصال به چت دستیار (در قدم‌های بعدی)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('به‌زودی')),
              );
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('بپرس از دستیار درباره‌ی این محصول'),
          ),
        ),
      ),
    );
  }
}