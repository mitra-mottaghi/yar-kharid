import 'package:flutter/foundation.dart';

/// نگهداری شناسه‌ی محصولات مورد علاقه (فعلاً فقط در حافظه‌ی اپ؛
/// بعداً به بک‌اند و دیتابیس وصل می‌شود).
class Favorites {
  Favorites._();

  static final ValueNotifier<Set<String>> ids = ValueNotifier<Set<String>>({});

  static void toggle(String id) {
    final next = {...ids.value};
    if (!next.remove(id)) next.add(id);
    ids.value = next;
  }
}