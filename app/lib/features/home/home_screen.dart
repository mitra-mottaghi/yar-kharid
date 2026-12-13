import 'package:material_ui/material_ui.dart';
import '../../core/models/product.dart';
import '../../core/services/api_client.dart';
import '../../core/services/product_service.dart';
import '../../core/state/favorites.dart';
import '../../core/state/navigation.dart';
import '../../core/state/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/load_error.dart';
import '../../core/widgets/user_avatar.dart';
import '../products/product_card.dart';
import '../products/product_detail_screen.dart';
import '../products/product_image.dart';
import '../products/product_list_screen.dart';

class _Category {
  /// نام دسته؛ همان نامی که توی محصولات استفاده شده.
  final String label;
  final String image;
  final IconData icon;

  const _Category(this.label, this.image, this.icon);
}

const _categories = [
  _Category('موبایل', 'category_mobile.jpg', Icons.smartphone_rounded),
  _Category('لپ‌تاپ', 'category_laptop.jpg', Icons.laptop_rounded),
  _Category('لوازم خانگی', 'category_home.jpg', Icons.kitchen_rounded),
  _Category('پوشاک', 'category_clothes.jpg', Icons.checkroom_rounded),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _suggested = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await ProductService.list();
      if (!mounted) return;
      setState(() {
        _suggested = items.take(3).toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'مشکلی پیش آمد، دوباره تلاش کن';
        _loading = false;
      });
    }
  }

  void _openList(BuildContext context, {String? category, String query = ''}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductListScreen(
          initialCategory: category,
          initialQuery: query,
        ),
      ),
    );
  }

  void _openProduct(BuildContext context, Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  Widget _buildSuggestions(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return LoadError(message: _error!, onRetry: _load);
    }
    if (_suggested.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: Text('محصولی برای نمایش نیست')),
      );
    }

    final featured = _suggested.first;
    return Column(
      children: [
        _FeaturedCard(
          product: featured,
          onTap: () => _openProduct(context, featured),
        ),
        const SizedBox(height: 12),
        for (final p in _suggested.skip(1)) ...[
          ProductCard(product: p, onTap: () => _openProduct(context, p)),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          ListView(
            // فضای خالی پایین، تا آخرین کارت زیر دکمه‌ی چسبان نماند
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              const _Header(),
              const SizedBox(height: 16),
              _SearchBar(
                onSubmit: (q) => _openList(context, query: q),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final size =
                      ((constraints.maxWidth / _categories.length) - 10)
                          .clamp(56.0, 92.0)
                          .toDouble();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final c in _categories)
                        _CategoryItem(
                          category: c,
                          size: size,
                          onTap: () => _openList(context, category: c.label),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'پیشنهادهای هوشمند',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openList(context),
                    child: const Text('مشاهده همه'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildSuggestions(context),
            ],
          ),
          // دکمه‌ی چسبان: با اسکرول سر جایش می‌ماند
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: ElevatedButton.icon(
              onPressed: () => AppNav.tabIndex.value = AppNav.assistant,
              style: ElevatedButton.styleFrom(
                elevation: 6,
                shadowColor: Colors.black54,
              ),
              icon: const Icon(Icons.smart_toy_rounded, size: 20),
              label: const Text('بپرس از دستیار'),
            ),
          ),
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
          child: const UserAvatar(radius: 24),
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

/// نوار جستجو: با زدن Enter یا دکمه‌ی جستجو، صفحه‌ی نتایج باز می‌شود.
class _SearchBar extends StatefulWidget {
  final void Function(String query) onSubmit;

  const _SearchBar({required this.onSubmit});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    widget.onSubmit(q);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: 'جستجو در محصولات...',
        prefixIcon: IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: _submit,
        ),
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

/// دکمه‌ی دسته‌بندی با عکس. متن دسته روی خود عکس است.
/// عکس‌ها حاشیه‌ی خالی دارند، پس کمی بزرگ‌نمایی می‌شوند تا کارت پر شود.
class _CategoryItem extends StatelessWidget {
  final _Category category;
  final double size;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.category,
    required this.size,
    required this.onTap,
  });

  Widget _fallback() {
    return Container(
      color: AppColors.white,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, color: AppColors.darkGreen, size: size * 0.4),
          const SizedBox(height: 4),
          Text(
            category.label,
            style: const TextStyle(fontSize: 11, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: category.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: size,
            height: size,
            child: ClipRect(
              child: Transform.scale(
                scale: 1.55,
                child: Image.asset(
                  'assets/images/${category.image}',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => _fallback(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// کارت بزرگ پیشنهادی با عکس درشت و قلب.
class _FeaturedCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _FeaturedCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ProductImage(
                  image: product.image,
                  category: product.category,
                  width: double.infinity,
                  height: 190,
                  radius: 0,
                ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: CircleAvatar(
                    backgroundColor: AppColors.white.withValues(alpha: 0.9),
                    child: ValueListenableBuilder<Set<String>>(
                      valueListenable: Favorites.ids,
                      builder: (context, ids, child) {
                        final liked = ids.contains(product.id);
                        return IconButton(
                          onPressed: () => Favorites.toggle(product.id),
                          icon: Icon(
                            liked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: liked ? Colors.red : Colors.black54,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatPrice(product.price),
                    style: const TextStyle(color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: AppColors.orange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatRating(product.rating),
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}