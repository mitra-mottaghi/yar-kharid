import db


def catalog_text() -> str:
    """فهرست محصولات به شکل متن، برای قرار دادن توی پرامپت هوش مصنوعی."""
    lines = []
    for p in db.list_products():
        specs = "، ".join(f"{k}: {v}" for k, v in p["specs"].items())
        lines.append(
            f"- {p['name']} | دسته: {p['category']} | "
            f"قیمت: {p['price']:,} تومان | امتیاز: {p['rating']} | {specs}"
        )
    return "\n".join(lines)