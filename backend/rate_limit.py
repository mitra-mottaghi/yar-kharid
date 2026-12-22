import math
import threading
import time
from collections import defaultdict, deque

from fastapi import HTTPException


class RateLimiter:
    """محدودیت تعداد درخواست برای هر کلید (فقط در حافظه‌ی سرور)."""

    def __init__(
        self,
        max_calls: int,
        per_seconds: int,
        message: str = "تعداد درخواست‌ها زیاد است",
    ):
        self.max_calls = max_calls
        self.per_seconds = per_seconds
        self.message = message
        self._hits = defaultdict(deque)
        self._lock = threading.Lock()

    def _prune(self, key, now):
        hits = self._hits.get(key)
        if hits is None:
            return None
        while hits and now - hits[0] > self.per_seconds:
            hits.popleft()
        if not hits:
            del self._hits[key]
            return None
        return hits

    def ensure_allowed(self, key) -> None:
        """اگه سهمیه پر شده باشد خطای ۴۲۹ می‌دهد (بدون ثبت درخواست جدید)."""
        now = time.monotonic()
        with self._lock:
            hits = self._prune(key, now)
            if hits is not None and len(hits) >= self.max_calls:
                wait = max(1, math.ceil(self.per_seconds - (now - hits[0])))
                raise HTTPException(
                    status_code=429,
                    detail=f"{self.message}، {wait} ثانیه دیگر دوباره تلاش کن",
                    headers={"Retry-After": str(wait)},
                )

    def record(self, key) -> None:
        now = time.monotonic()
        with self._lock:
            if len(self._hits) > 10000:
                for k in list(self._hits):
                    self._prune(k, now)
            self._hits[key].append(now)

    def check(self, key) -> None:
        """بررسی و ثبت یک درخواست (برای چت و ثبت‌نام)."""
        self.ensure_allowed(key)
        self.record(key)

    def reset(self, key) -> None:
        with self._lock:
            self._hits.pop(key, None)