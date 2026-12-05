import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

class _Category {
  final IconData icon;
  final String label;
  const _Category(this.icon, this.label);
}

class _Product {
  final String name;
  final String price;
  final String rating;
  const _Product(this.name, this.price, this.rating);
}

const _categories = [
  _Category(Icons.smartphone_rounded, 'موبایل'),
  _Category(Icons.laptop_rounded, 'لپ‌تاپ'),
  _Category(Icons.kitchen_rounded, 'لوازم خانگی'),
  _Category(Icons.checkroom_rounded, 'پوشاک'),
];

const _products = [
  _Product('گوشی سامسونگ A15', '۱۸,۹۰۰,۰۰۰ تومان', '۴.۸'),
  _Product('گوشی شیائومی Redmi 13', '۱۶,۹۰۰,۰۰۰ تومان', '۴.۶'),
  _Product('هدفون سونی', '۲,۵۰۰,۰۰۰ تومان', '۴.۶'),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
              for (final c in _categories) _CategoryItem(category: c),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'پیشنهادهای هوشمند',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final p in _products) ...[
            _ProductCard(product: p),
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
        const CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.green,
          child: Icon(Icons.person_rounded, color: AppColors.white),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'سلام! 👋',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text('امروز دنبال چی می‌گردی؟'),
            ],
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
        fillColor: AppColors.white,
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
  const _CategoryItem({required this.category});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
          ),
          child: Icon(category.icon, color: AppColors.green, size: 30),
        ),
        const SizedBox(height: 6),
        Text(category.label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final _Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // جای عکس محصول؛ بعداً با عکس خودت عوضش کن
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.image_rounded,
              size: 40,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(product.price),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(product.rating),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                  ),
                  icon: const Icon(Icons.smart_toy_rounded, size: 18),
                  label: const Text('بپرس از دستیار'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}