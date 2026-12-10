import re

_EMAIL = re.compile(r"^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$")
_PHONE = re.compile(r"^09[0-9]{9}$")
_NAME = re.compile(r"^(?:[^\W\d_]|[ \u200c]){2,30}$")

_TABLE = str.maketrans("۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩", "0123456789" * 2)


def normalize_identifier(value: str) -> str:
    v = value.strip().translate(_TABLE)
    if "@" in v:
        return v.lower()
    return re.sub(r"[\s\-]", "", v)


def is_email(v: str) -> bool:
    return bool(_EMAIL.match(v))


def is_phone(v: str) -> bool:
    return bool(_PHONE.match(v))


def check_name(value: str) -> str:
    v = value.strip()
    if not _NAME.match(v):
        raise ValueError("نام باید ۲ تا ۳۰ حرف باشد (بدون عدد و نماد)")
    return v


def check_identifier(value: str) -> str:
    v = normalize_identifier(value)
    if len(v) > 60 or not (is_email(v) or is_phone(v)):
        raise ValueError("ایمیل یا شماره موبایل معتبر نیست")
    return v


def check_password(value: str) -> None:
    if not 8 <= len(value) <= 64:
        raise ValueError("رمز باید ۸ تا ۶۴ کاراکتر باشد")
    if " " in value:
        raise ValueError("رمز نباید فاصله داشته باشد")
    if not any(c.isalpha() for c in value) or not any(c in "0123456789" for c in value):
        raise ValueError("رمز باید هم حرف و هم عدد داشته باشد")


def check_optional_email(value: str):
    v = normalize_identifier(value)
    if not v:
        return None
    if len(v) > 60 or not is_email(v):
        raise ValueError("ایمیل معتبر نیست")
    return v


def check_optional_phone(value: str):
    v = normalize_identifier(value)
    if not v:
        return None
    if not is_phone(v):
        raise ValueError("شماره موبایل معتبر نیست (مثلاً 09123456789)")
    return v


def split_identifier(identifier: str):
    """(email, phone) را برمی‌گرداند؛ یکی از آن‌ها None است."""
    if is_email(identifier):
        return identifier, None
    return None, identifier