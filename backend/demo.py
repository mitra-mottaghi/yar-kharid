import re

import db
from search_text import normalize_search

_FA = str.maketrans("0123456789", "۰۱۲۳۴۵۶۷۸۹")

# کلمه‌های هر دسته (بدون فاصله و نیم‌فاصله، چون متن هم همین‌طور یکسان می‌شود)
_CATEGORY_WORDS = {
    "موبایل": ["گوشی", "تلفن", "smartphone"],
    "لپتاپ": ["laptop", "نوتبوک"],
    "لوازمخانگی": ["لوازم", "خانگی", "جاروبرقی", "ساندویچ"],
    "پوشاک": ["لباس", "کفش"],
}

# نوشتن فارسی اسم برندها/مدل‌ها ← نوشتن لاتین آن‌ها
_ALIASES = {
    "آیفون": "iphone",
    "ایفون": "iphone",
    "گلکسی": "galaxy",
    "ردمی": "redmi",
    "ویوبوک": "vivobook",
    "ایدیاپد": "ideapad",
}

# کلمه‌هایی که اسم دسته‌اند و برای تشخیص محصول به کار نمی‌روند
_GENERIC = {"گوشی", "لپتاپ"}


def fa(text) -> str:
    return str(text).translate(_FA)


def fa_price(price: int) -> str:
    return f"{fa(f'{price:,}')} تومان"


def fa_rating(rating: float) -> str:
    return fa(f"{rating:.1f}")


def _words(text: str) -> list:
    return re.findall(r"\w+", text)


def _name_tokens(name: str) -> set:
    tokens = set(_words(normalize_search(name)))
    return {t for t in tokens if t not in _GENERIC and not t.isdigit() and len(t) >= 3}


def _detect_category(squash: str, products: list):
    seen = []
    for p in products:
        if p["category"] not in seen:
            seen.append(p["category"])

    for cat in seen:
        key = normalize_search(cat).replace(" ", "")
        words = [key] + _CATEGORY_WORDS.get(key, [])
        if any(w in squash for w in words):
            return cat
    return None


def _parse_budget(t: str):
    """(حداقل قیمت، حداکثر قیمت) را از متن درمی‌آورد؛ مقدار نامشخص None است."""
    m = re.search(r"(\d+(?:\.\d+)?)\s*میلیون", t)
    if m:
        value = int(float(m.group(1)) * 1_000_000)
    else:
        m = re.search(r"\b(\d{7,})\b", t)
        if not m:
            return None, None
        value = int(m.group(1))

    if re.search(r"بالای|بیشتر|بیش از|حداقل", t):
        return value, None
    return None, value


def _line(p: dict) -> str:
    return f"«{p['name']}» — {fa_price(p['price'])}، امتیاز {fa_rating(p['rating'])}"


def _compare(a: dict, b: dict) -> str:
    cheaper = a if a["price"] <= b["price"] else b
    better = a if a["rating"] >= b["rating"] else b

    lines = ["مقایسه‌ی سریع:", "", f"• {_line(a)}", f"• {_line(b)}", ""]
    for key in [k for k in a["specs"] if k in b["specs"]][:3]:
        lines.append(f"• {key}: {a['specs'][key]} در برابر {b['specs'][key]}")
    lines.append("")

    if cheaper is better:
        lines.append(f"«{cheaper['name']}» هم ارزان‌تر است و هم امتیاز بالاتری دارد.")
    else:
        lines.append(
            f"«{cheaper['name']}» ارزان‌تر است و «{better['name']}» امتیاز بالاتری دارد."
        )
    lines.append("برای دیدن جدول کامل، هر دو را از صفحه‌ی محصول به مقایسه اضافه کن.")
    return "\n".join(lines)


def _describe(p: dict, prefix: str) -> str:
    specs = "، ".join(f"{k}: {v}" for k, v in list(p["specs"].items())[:3])
    return (
        f"{prefix}«{p['name']}» با قیمت {fa_price(p['price'])} و امتیاز "
        f"{fa_rating(p['rating'])}: {p['description']}\n"
        f"مشخصات: {specs}.\n"
        "اگر خواستی با محصول دیگری مقایسه‌اش کنم، اسمش را بگو."
    )


def _no_match(products: list, category, prefix: str) -> str:
    base = [p for p in products if category is None or p["category"] == category]
    msg = f"{prefix}با این شرایط محصولی در فهرستم نیست."
    if base:
        cheapest = min(base, key=lambda p: p["price"])
        msg += f" ارزان‌ترین گزینه‌ی موجود: {_line(cheapest)}."
    return msg


def demo_reply(text: str, username: str = "") -> str:
    """پاسخ نمایشی بر اساس محصولات دیتابیس (بدون نیاز به هوش مصنوعی)."""
    products = db.list_products()
    if not products:
        return "فعلاً محصولی در فهرست ندارم."

    t = normalize_search(text)
    squash = t.replace(" ", "")
    words = {_ALIASES.get(w, w) for w in _words(t)}

    name = username.strip()
    prefix = f"{name}، " if name else ""

    category = _detect_category(squash, products)
    min_price, max_price = _parse_budget(t)
    mentioned = [p for p in products if _name_tokens(p["name"]) & words]

    pool = [p for p in products if category is None or p["category"] == category]
    if min_price is not None:
        pool = [p for p in pool if p["price"] >= min_price]
    if max_price is not None:
        pool = [p for p in pool if p["price"] <= max_price]

    # مقایسه
    if len(mentioned) >= 2 or "مقایسه" in squash:
        if len(mentioned) >= 2:
            a, b = mentioned[0], mentioned[1]
        else:
            cat = category or "موبایل"
            ranked = sorted(
                (p for p in products if p["category"] == cat),
                key=lambda p: -p["rating"],
            )
            if len(ranked) < 2:
                return f"{prefix}برای مقایسه حداقل دو محصول لازم است."
            a, b = ranked[0], ranked[1]
        return _compare(a, b)

    # توضیح درباره‌ی یک محصول مشخص
    if len(mentioned) == 1:
        return _describe(mentioned[0], prefix)

    # دوربین
    if "دوربین" in squash:
        phones = [p for p in products if p["category"] == "موبایل"]
        if phones:
            best = max(phones, key=lambda p: p["rating"])
            reply = (
                f"{prefix}برای دوربین، «{best['name']}» "
                f"({fa_price(best['price'])}) گزینه‌ی قوی‌تری است."
            )
            cheaper = [
                p for p in phones if "دوربین" in p["description"] and p is not best
            ]
            if cheaper:
                alt = min(cheaper, key=lambda p: p["price"])
                reply += (
                    f" اگر بودجه‌ات کمتر است، «{alt['name']}» "
                    f"({fa_price(alt['price'])}) هم گزینه‌ی خوبی است: {alt['description']}"
                )
            return reply

    cat_phrase = f" در دسته‌ی {category}" if category else ""

    # ارزان‌ترین
    if "ارزان" in squash:
        if not pool:
            return _no_match(products, category, prefix)
        cheapest = min(pool, key=lambda p: p["price"])
        return f"{prefix}ارزان‌ترین گزینه{cat_phrase}: {_line(cheapest)}."

    # بهترین، بودجه یا دسته
    wants_best = any(w in squash for w in ("بهترین", "پیشنهاد", "توصیه", "مناسب"))
    if wants_best or min_price is not None or max_price is not None or category:
        if not pool:
            return _no_match(products, category, prefix)
        ranked = sorted(pool, key=lambda p: -p["rating"])[:3]
        header = f"{prefix}این گزینه‌ها{cat_phrase} را پیشنهاد می‌کنم:"
        body = "\n".join(f"• {_line(p)}" for p in ranked)
        return f"{header}\n{body}"

    # سلام یا سؤال نامشخص
    greeting = f"سلام {name}! 👋" if name else "سلام! 👋"
    if "سلام" not in t:
        greeting = f"{prefix}بیشتر توضیح بده."
    return (
        f"{greeting} من می‌توانم موبایل، لپ‌تاپ، لوازم خانگی و پوشاک را بر اساس "
        "بودجه‌ات پیشنهاد بدهم و محصولات را مقایسه کنم. "
        "مثلاً بپرس: «بهترین گوشی زیر ۲۰ میلیون» یا «گلکسی و آیفون را مقایسه کن»."
    )