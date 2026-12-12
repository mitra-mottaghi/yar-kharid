# یکسان‌سازی متن برای جستجو: حروف عربی، ارقام فارسی/عربی و نیم‌فاصله
_MAP = {"ي": "ی", "ك": "ک", "\u200c": None}
for _i, _ch in enumerate("۰۱۲۳۴۵۶۷۸۹"):
    _MAP[_ch] = str(_i)
for _i, _ch in enumerate("٠١٢٣٤٥٦٧٨٩"):
    _MAP[_ch] = str(_i)

_TABLE = str.maketrans(_MAP)


def normalize_search(text: str) -> str:
    return text.translate(_TABLE).lower().strip()