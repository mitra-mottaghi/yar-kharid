PRODUCTS = [
    {"name": "گوشی سامسونگ Galaxy A15", "category": "موبایل", "price": 18_900_000},
    {"name": "گوشی شیائومی Redmi 13", "category": "موبایل", "price": 16_900_000},
    {"name": "گوشی اپل iPhone 15", "category": "موبایل", "price": 69_900_000},
    {"name": "لپ‌تاپ ایسوس Vivobook 15", "category": "لپ‌تاپ", "price": 42_000_000},
    {"name": "لپ‌تاپ لنوو IdeaPad 3", "category": "لپ‌تاپ", "price": 35_500_000},
]


def to_fa_price(price: int) -> str:
    text = f"{price:,}".translate(str.maketrans("0123456789", "۰۱۲۳۴۵۶۷۸۹"))
    return f"{text} تومان"


def demo_reply(text: str, username: str = "") -> str:
    """پاسخ‌های ساده‌ی نمایشی بدون نیاز به هوش مصنوعی."""
    greeting = f"{username}، " if username.strip() else ""
    is_laptop = "لپ" in text
    category = "لپ‌تاپ" if is_laptop else "موبایل"
    items = [p for p in PRODUCTS if p["category"] == category]

    if "ارزان" in text:
        best = min(items, key=lambda p: p["price"])
        return f"{greeting}ارزان‌ترین {category} در لیست من «{best['name']}» با قیمت {to_fa_price(best['price'])} است."

    if "مقایسه" in text:
        a, b = items[0], items[1]
        return (
            f"{greeting}«{a['name']}» ({to_fa_price(a['price'])}) و "
            f"«{b['name']}» ({to_fa_price(b['price'])}) را می‌توانی توی صفحه‌ی "
            "جزئیات به مقایسه اضافه کنی و جدول کنار هم ببینی."
        )

    if "دوربین" in text:
        return (
            f"{greeting}برای دوربین، «گوشی اپل iPhone 15» گزینه‌ی قوی‌تری است "
            "و اگر بودجه‌ات کمتر است «گوشی شیائومی Redmi 13» دوربین ۱۰۸ مگاپیکسلی دارد."
        )

    if "۲۰" in text or "20" in text:
        cheap = [p for p in items if p["price"] <= 20_000_000]
        if cheap:
            names = " و ".join(f"«{p['name']}»" for p in cheap)
            return f"{greeting}زیر ۲۰ میلیون تومان این گزینه‌ها را دارم: {names}."

    return (
        f"{greeting}این پاسخ نمایشی است. بپرس «ارزان‌ترین گوشی»، "
        "«مقایسه کن» یا «بهترین دوربین» تا نمونه‌ی جواب را ببینی."
    )