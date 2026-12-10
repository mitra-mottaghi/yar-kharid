import '../models/product.dart';

// قیمت‌ها و مشخصات آزمایشی هستند. بعداً از دیتابیس واقعی می‌آیند.
//
// برای لینک دقیق یک محصول، آدرس صفحه‌اش رو از مرورگر کپی کن و اضافه کن:
//   storeLinks: {
//     'digikala': 'آدرس کپی‌شده',
//     'torob': 'آدرس کپی‌شده',
//   },

const List<Product> sampleProducts = [
  Product(
    id: 'p1',
    name: 'گوشی سامسونگ Galaxy A15',
    category: 'موبایل',
    price: 18900000,
    rating: 4.8,
    description: 'گوشی اقتصادی با صفحه‌نمایش بزرگ و باتری قوی.',
    image: 'galaxy_a15.jpg',
    specs: {
      'صفحه‌نمایش': '۶.۵ اینچ',
      'رم': '۸ گیگابایت',
      'حافظه': '۲۵۶ گیگابایت',
      'باتری': '۵۰۰۰ میلی‌آمپر',
    },
  ),
  Product(
    id: 'p2',
    name: 'گوشی شیائومی Redmi 13',
    category: 'موبایل',
    price: 16900000,
    rating: 4.6,
    description: 'گوشی با دوربین ۱۰۸ مگاپیکسلی و قیمت مناسب.',
    image: 'redmi_13.jpg',
    specs: {
      'صفحه‌نمایش': '۶.۷۹ اینچ',
      'رم': '۸ گیگابایت',
      'حافظه': '۲۵۶ گیگابایت',
      'باتری': '۵۰۳۰ میلی‌آمپر',
    },
  ),
  Product(
    id: 'p3',
    name: 'گوشی اپل iPhone 15',
    category: 'موبایل',
    price: 69900000,
    rating: 4.9,
    description: 'گوشی پرچم‌دار اپل با دوربین عالی.',
    image: 'iphone_15.jpg',
    specs: {
      'صفحه‌نمایش': '۶.۱ اینچ',
      'رم': '۶ گیگابایت',
      'حافظه': '۱۲۸ گیگابایت',
      'باتری': '۳۳۴۹ میلی‌آمپر',
    },
  ),
  Product(
    id: 'p4',
    name: 'لپ‌تاپ ایسوس Vivobook 15',
    category: 'لپ‌تاپ',
    price: 42000000,
    rating: 4.4,
    description: 'لپ‌تاپ مناسب کار روزمره و دانشجویی.',
    image: 'vivobook_15.jpg',
    specs: {
      'صفحه‌نمایش': '۱۵.۶ اینچ',
      'رم': '۱۶ گیگابایت',
      'حافظه': '۵۱۲ گیگابایت SSD',
      'پردازنده': 'Core i5',
    },
  ),
  Product(
    id: 'p5',
    name: 'لپ‌تاپ لنوو IdeaPad 3',
    category: 'لپ‌تاپ',
    price: 35500000,
    rating: 4.3,
    description: 'لپ‌تاپ اقتصادی با عملکرد خوب.',
    image: 'ideapad_3.jpg',
    specs: {
      'صفحه‌نمایش': '۱۵.۶ اینچ',
      'رم': '۸ گیگابایت',
      'حافظه': '۵۱۲ گیگابایت SSD',
      'پردازنده': 'Ryzen 5',
    },
  ),
  Product(
    id: 'p6',
    name: 'جاروبرقی بوش',
    category: 'لوازم خانگی',
    price: 9800000,
    rating: 4.2,
    description: 'جاروبرقی قدرتمند با فیلتر هپا.',
    image: 'vacuum.jpg',
    specs: {
      'توان': '۲۰۰۰ وات',
      'ظرفیت': '۳ لیتر',
      'وزن': '۵ کیلوگرم',
    },
  ),
  Product(
    id: 'p7',
    name: 'ساندویچ‌ساز فیلیپس',
    category: 'لوازم خانگی',
    price: 2100000,
    rating: 4.1,
    description: 'ساندویچ‌ساز با صفحات نچسب.',
    image: 'sandwich_maker.webp',
    specs: {
      'توان': '۷۵۰ وات',
      'جنس صفحه': 'نچسب',
    },
  ),
  Product(
    id: 'p8',
    name: 'کفش ورزشی مردانه',
    category: 'پوشاک',
    price: 3200000,
    rating: 4.5,
    description: 'کفش سبک و راحت برای پیاده‌روی و دویدن.',
    image: 'sport_shoes.jpg',
    specs: {
      'جنس': 'پارچه‌ای تنفس‌پذیر',
      'کاربری': 'پیاده‌روی و دویدن',
    },
  ),
];