import 'package:material_ui/material_ui.dart';
import '../../core/data/sample_products.dart';
import '../../core/state/navigation.dart';
import '../../core/state/settings.dart';
import '../../core/theme/app_colors.dart';
import '../products/product_card.dart';
import '../products/product_detail_screen.dart';
import '../products/product_list_screen.dart';

class _Category {
  final IconData icon;
  final String label;
  const _Category(this.icon, this.label);
}

const _categories = [
  _Category(Icons.smartphone_rounded, 'موبایل'),
  _Category(Icons.laptop_rounded, 'لپ‌تاپ'),
  _Category(Icons.kitchen_rounded, 'لوازم خانگی'),
  _Category(Icons.checkroom_rounded, 'پوشاک'),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openList(BuildContext context, [String? category]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductListScreen(initialCategory: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _Header(),
          const SizedBox(height: 16),
          const _SearchBar(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final c in _categories)
                _CategoryItem(
                  category: c,
                  onTap: () => _openList(context, c.label),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'پیشنهادهای هوشمند',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => _openList(context),
                child: const Text('مشاهده همه'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in sampleProducts.take(3)) ...[
            ProductCard(
              product: p,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: p),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () => AppNav.tabIndex.value = AppNav.profile,
          child: const CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.green,
            child: Icon(Icons.person_rounded, color: AppColors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: Settings.username,
            builder: (context, name, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سلام $name! 👋',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('امروز دنبال چی می‌گردی؟'),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'جستجو در محصولات...',
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: AppColors.field(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final _Category category;
  final VoidCallback onTap;

  const _CategoryItem({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.5),
                ),
              ),
              child: Icon(
                category.icon,
                color: AppColors.darkGreen,
                size: 30,
              ),
            ),
            const SizedBox(height: 6),
            Text(category.label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}