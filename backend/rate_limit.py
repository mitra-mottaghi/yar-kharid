import math
import threading
import time
from collections import defaultdict, deque

from fastapi import HTTPException


class RateLimiter:
    """محدودیت تعداد درخواست برای هر کاربر (فقط در حافظه‌ی سرور)."""

    def __init__(self, max_calls: int, per_seconds: int):
        self.max_calls = max_calls
        self.per_seconds = per_seconds
        self._hits = defaultdict(deque)
        self._lock = threading.Lock()

    def check(self, key) -> None:
        now = time.monotonic()
        with self._lock:
            hits = self._hits[key]
            while hits and now - hits[0] > self.per_seconds:
                hits.popleft()

            if len(hits) >= self.max_calls:
                wait = max(1, math.ceil(self.per_seconds - (now - hits[0])))
                raise HTTPException(
                    status_code=429,
                    detail=f"تعداد پیام‌ها زیاد است، {wait} ثانیه دیگر دوباره تلاش کن",
                    headers={"Retry-After": str(wait)},
                )

            hits.append(now)