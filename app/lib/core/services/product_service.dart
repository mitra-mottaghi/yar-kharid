import '../models/product.dart';
import 'api_client.dart';

class ProductService {
  ProductService._();

  /// کش ساده برای محصولات تا صفحه‌هایی مثل علاقه‌مندی‌ها و مقایسه
  /// بتوانند محصول را با شناسه پیدا کنند.
  static final Map<String, Product> _cache = {};

  static Product? byId(String id) => _cache[id];

  /// sort: price_asc، price_desc یا rating (خالی یعنی ترتیب پیش‌فرض)
  static Future<List<Product>> list({
    String q = '',
    String category = '',
    String sort = '',
  }) async {
    final query = <String, String>{
      if (q.trim().isNotEmpty) 'q': q.trim(),
      if (category.isNotEmpty) 'category': category,
      if (sort.isNotEmpty) 'sort': sort,
    };

    final data = await ApiClient.getList(
      '/products',
      query: query.isEmpty ? null : query,
    );

    final products = [
      for (final item in data) Product.fromJson(item as Map<String, dynamic>),
    ];
    for (final p in products) {
      _cache[p.id] = p;
    }
    return products;
  }
}