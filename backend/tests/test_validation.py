import pytest

import validation
from search_text import normalize_search


def test_normalize_identifier():
    assert validation.normalize_identifier("۰۹۱۲۳۴۵۶۷۸۹") == "09123456789"
    assert validation.normalize_identifier(" Test@Mail.COM ") == "test@mail.com"
    assert validation.normalize_identifier("0912-345 6789") == "09123456789"


def test_check_identifier():
    assert validation.check_identifier("09123456789") == "09123456789"
    assert validation.check_identifier("User@Mail.com") == "user@mail.com"
    for bad in ["abc", "0912", "09123", "a@b", ""]:
        with pytest.raises(ValueError):
            validation.check_identifier(bad)


def test_check_password():
    validation.check_password("abc12345")
    for bad in ["12345678", "abcdefgh", "abc 12345", "a1", "x" * 65]:
        with pytest.raises(ValueError):
            validation.check_password(bad)


def test_check_name():
    assert validation.check_name("  میترا ") == "میترا"
    for bad in ["a1", "م", "x" * 31]:
        with pytest.raises(ValueError):
            validation.check_name(bad)


def test_optional_fields():
    assert validation.check_optional_email("") is None
    assert validation.check_optional_phone("") is None
    with pytest.raises(ValueError):
        validation.check_optional_email("bad")
    with pytest.raises(ValueError):
        validation.check_optional_phone("123")


def test_normalize_search():
    assert normalize_search("لپ‌تاپ ۱۵") == "لپتاپ 15"
    assert normalize_search("كتاب") == "کتاب"
