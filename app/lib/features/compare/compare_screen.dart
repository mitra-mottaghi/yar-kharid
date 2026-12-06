import 'package:material_ui/material_ui.dart';
import '../../core/data/sample_products.dart';
import '../../core/models/product.dart';
import '../../core/state/compare.dart';
import '../../core/theme/app_colors.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مقایسه محصولات'),
        actions: [
          TextButton(
            onPressed: Compare.clear,
            child: const Text('پاک کردن'),
          ),
        ],
      ),
      body: ValueListenableBuilder<List<String>>(
        valueListenable: Compare.ids,
        builder: (context, ids, child) {
          final products = [
            for (final id in ids) sampleProducts.firstWhere((p) => p.id == id),
          ];
          if (products.length < 2) return const _EmptyState();
          return _CompareTable(products: products);
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.compare_arrows_rounded, size: 72, color: AppColors.gold),
            SizedBox(height: 12),
            Text(
              'حداقل دو محصول انتخاب کن',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              'از صفحه‌ی جزئیات هر محصول، «افزودن به مقایسه» را بزن',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareTable extends StatelessWidget {
  final List<Product> products;

  const _CompareTable({required this.products});

  @override
  Widget build(BuildContext context) {
    // همه‌ی ویژگی‌های فنی، به ترتیب اولین ظهور
    final specKeys = <String>[];
    for (final p in products) {
      for (final k in p.specs.keys) {
        if (!specKeys.contains(k)) specKeys.add(k);
      }
    }

    final bestPrice =
        products.map((p) => p.price).reduce((a, b) => a < b ? a : b);
    final bestRating =
        products.map((p) => p.rating).reduce((a, b) => a > b ? a : b);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Table(
          columnWidths: const {0: FixedColumnWidth(88)},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(
            horizontalInside: BorderSide(
              color: AppColors.gold.withValues(alpha: 0.4),
            ),
          ),
          children: [
            TableRow(
              children: [
                const SizedBox.shrink(),
                for (final p in products) _HeaderCell(product: p),
              ],
            ),
            TableRow(
              children: [
                const _LabelCell('قیمت'),
                for (final p in products)
                  _ValueCell(
                    formatPrice(p.price),
                    highlight: p.price == bestPrice,
                  ),
              ],
            ),
            TableRow(
              children: [
                const _LabelCell('امتیاز'),
                for (final p in products)
                  _ValueCell(
                    formatRating(p.rating),
                    highlight: p.rating == bestRating,
                  ),
              ],
            ),
            for (final key in specKeys)
              TableRow(
                children: [
                  _LabelCell(key),
                  for (final p in products) _ValueCell(p.specs[key] ?? '—'),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final Product product;

  const _HeaderCell({required this.product});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          // جای عکس محصول؛ بعداً با عکس خودت عوضش کن
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.image_rounded, color: AppColors.gold),
          ),
          const SizedBox(height: 6),
          Text(
            product.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          IconButton(
            iconSize: 18,
            tooltip: 'حذف از مقایسه',
            onPressed: () => Compare.toggle(product.id),
            icon: const Icon(Icons.close_rounded, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _LabelCell extends StatelessWidget {
  final String text;

  const _LabelCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.black54),
      ),
    );
  }
}

class _ValueCell extends StatelessWidget {
  final String text;
  final bool highlight;

  const _ValueCell(this.text, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: highlight ? AppColors.green.withValues(alpha: 0.15) : null,
      padding: const EdgeInsets.all(10),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: Colors.black87,
          fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}