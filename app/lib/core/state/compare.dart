import 'package:flutter/foundation.dart';

/// لیست محصولات انتخاب‌شده برای مقایسه (فعلاً فقط در حافظه‌ی اپ).
class Compare {
  Compare._();

  static const maxItems = 3;

  static final ValueNotifier<List<String>> ids =
      ValueNotifier<List<String>>([]);

  /// اگه محصول توی لیست باشه حذفش می‌کنه، وگرنه اضافه می‌کنه.
  /// اگه لیست پر باشه و اضافه نشه، false برمی‌گردونه.
  static bool toggle(String id) {
    final list = [...ids.value];
    if (list.remove(id)) {
      ids.value = list;
      return true;
    }
    if (list.length >= maxItems) return false;
    list.add(id);
    ids.value = list;
    return true;
  }

  static void clear() => ids.value = [];
}