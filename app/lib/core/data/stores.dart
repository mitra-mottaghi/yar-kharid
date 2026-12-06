import '../models/product.dart';

class Store {
  final String id;
  final String name;
  final String searchBase;

  const Store({
    required this.id,
    required this.name,
    required this.searchBase,
  });
}

// اگه لینک جستجوی یک فروشگاه درست باز نشد، فقط searchBase همون رو عوض کن.
const stores = [
  Store(
    id: 'digikala',
    name: 'دیجی‌کالا',
    searchBase: 'https://www.digikala.com/search/?q=',
  ),
  Store(
    id: 'torob',
    name: 'ترب',
    searchBase: 'https://torob.com/search/?query=',
  ),
  Store(
    id: 'technolife',
    name: 'تکنولایف',
    searchBase: 'https://www.technolife.com/product/list/search?q=',
  ),
  Store(
    id: 'emalls',
    name: 'ایمالز',
    searchBase: 'https://emalls.ir/search?q=',
  ),
];

/// اگه برای محصول لینک دقیق گذاشته باشی همان، وگرنه لینک جستجوی اسمش.
String storeLink(Product product, Store store) {
  return product.storeLinks[store.id] ??
      '${store.searchBase}${Uri.encodeQueryComponent(product.name)}';
}