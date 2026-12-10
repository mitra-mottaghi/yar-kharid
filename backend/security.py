import base64
import hashlib
import hmac
import os
import time

import jwt

TOKEN_TTL_SECONDS = 60 * 60 * 24 * 7  # یک هفته
_SCRYPT = {"n": 2**14, "r": 8, "p": 1}


def _secret() -> str:
    secret = os.getenv("JWT_SECRET")
    if not secret:
        raise RuntimeError("JWT_SECRET در فایل .env تنظیم نشده است")
    return secret


def hash_password(password: str) -> str:
    salt = os.urandom(16)
    digest = hashlib.scrypt(password.encode(), salt=salt, dklen=32, **_SCRYPT)
    return "scrypt${}${}".format(
        base64.b64encode(salt).decode(), base64.b64encode(digest).decode()
    )


def verify_password(password: str, stored: str) -> bool:
    try:
        _, salt_b64, hash_b64 = stored.split("$")
        salt = base64.b64decode(salt_b64)
        expected = base64.b64decode(hash_b64)
        digest = hashlib.scrypt(
            password.encode(), salt=salt, dklen=len(expected), **_SCRYPT
        )
    except Exception:
        return False
    return hmac.compare_digest(digest, expected)


def create_token(user_id: int) -> str:
    now = int(time.time())
    payload = {"sub": str(user_id), "iat": now, "exp": now + TOKEN_TTL_SECONDS}
    return jwt.encode(payload, _secret(), algorithm="HS256")


def decode_token(token: str):
    """شناسه‌ی کاربر را برمی‌گرداند، یا None اگر توکن نامعتبر/منقضی باشد."""
    try:
        payload = jwt.decode(token, _secret(), algorithms=["HS256"])
        return int(payload["sub"])
    except Exception:
        return None