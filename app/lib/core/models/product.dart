class Product {
  final String id;
  final String name;
  final String category;
  final int price;
  final double rating;
  final String description;
  final Map<String, String> specs;

  /// اسم فایل عکس داخل assets/images (مثلاً 'galaxy_a15.jpg').
  /// اگه خالی باشد، کادر جایگزین نشان داده می‌شود.
  final String? image;

  /// لینک دقیق صفحه‌ی محصول در هر فروشگاه (اختیاری).
  /// کلیدها: digikala, torob, technolife, emalls
  final Map<String, String> storeLinks;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.description,
    required this.specs,
    this.image,
    this.storeLinks = const {},
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toInt(),
      rating: (json['rating'] as num).toDouble(),
      description: json['description'] as String,
      specs: Map<String, String>.from(json['specs'] as Map),
      image: json['image'] as String?,
      storeLinks: Map<String, String>.from(
        (json['store_links'] as Map?) ?? const {},
      ),
    );
  }
}

/// تبدیل ارقام انگلیسی به فارسی
String toFa(String input) {
  const en = '0123456789';
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  var out = input;
  for (var i = 0; i < en.length; i++) {
    out = out.replaceAll(en[i], fa[i]);
  }
  return out;
}

/// مثال: 18900000 ← ۱۸,۹۰۰,۰۰۰ تومان
String formatPrice(int price) {
  final s = price.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return '${toFa(buf.toString())} تومان';
}

String formatRating(double rating) => toFa(rating.toStringAsFixed(1));