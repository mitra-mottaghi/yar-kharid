import os
import sys
import tempfile
from pathlib import Path

# تنظیمات تست باید قبل از import کردن برنامه اعمال شوند
os.environ["JWT_SECRET"] = "test-secret-key-for-ci-0123456789abcdef-long"
os.environ["AI_MODE"] = "demo"
os.environ["DEEPSEEK_API_KEY"] = ""

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import pytest  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402

import db  # noqa: E402

# دیتابیس موقت: به دیتابیس واقعی دست نمی‌زند
_tmp = tempfile.TemporaryDirectory()
db.DB_PATH = Path(_tmp.name) / "test.db"

import main  # noqa: E402

# عکس‌های تست هم در پوشه‌ی موقت ذخیره می‌شوند
main.AVATAR_DIR = Path(_tmp.name) / "avatars"
main.AVATAR_DIR.mkdir(parents=True, exist_ok=True)


@pytest.fixture(autouse=True)
def clean_state():
    """قبل از هر تست: کاربرها و محدودیت‌ها پاک می‌شوند."""
    with db.connection() as conn:
        conn.execute("DELETE FROM users")
    for limiter in (main.chat_limiter, main.login_limiter, main.register_limiter):
        limiter._hits.clear()
    yield


@pytest.fixture
def client():
    return TestClient(main.app)
