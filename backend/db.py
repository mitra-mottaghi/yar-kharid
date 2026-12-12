import json
import sqlite3
from contextlib import contextmanager
from pathlib import Path

from search_text import normalize_search
from seed_products import SEED_PRODUCTS

DB_PATH = Path(__file__).parent / "yar_kharid.db"


@contextmanager
def connection():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def init_db() -> None:
    with connection() as conn:
        conn.execute(
            """
            CREATE TABLE IF NOT EXISTS users (
                id            INTEGER PRIMARY KEY AUTOINCREMENT,
                name          TEXT NOT NULL,
                email         TEXT UNIQUE,
                phone         TEXT UNIQUE,
                password_hash TEXT NOT NULL,
                avatar        TEXT,
                created_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        conn.execute(
            """
            CREATE TABLE IF NOT EXISTS products (
                id           TEXT PRIMARY KEY,
                name         TEXT NOT NULL,
                category     TEXT NOT NULL,
                price        INTEGER NOT NULL,
                rating       REAL NOT NULL,
                description  TEXT NOT NULL,
                specs        TEXT NOT NULL,
                image        TEXT,
                store_links  TEXT NOT NULL,
                search_text  TEXT NOT NULL,
                position     INTEGER NOT NULL
            )
            """
        )
    seed_products()


def seed_products() -> None:
    """محصولات اولیه را توی دیتابیس می‌گذارد (یا به‌روز می‌کند)."""
    with connection() as conn:
        for position, p in enumerate(SEED_PRODUCTS):
            search_text = normalize_search(
                " ".join([p["name"], p["category"], p["description"]])
            )
            conn.execute(
                """
                INSERT OR REPLACE INTO products
                (id, name, category, price, rating, description, specs,
                 image, store_links, search_text, position)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    p["id"],
                    p["name"],
                    p["category"],
                    p["price"],
                    p["rating"],
                    p["description"],
                    json.dumps(p["specs"], ensure_ascii=False),
                    p.get("image"),
                    json.dumps(p.get("store_links", {}), ensure_ascii=False),
                    search_text,
                    position,
                ),
            )


# ---------- کاربرها ----------


def create_user(name, email, phone, password_hash) -> int:
    with connection() as conn:
        cur = conn.execute(
            "INSERT INTO users (name, email, phone, password_hash) VALUES (?, ?, ?, ?)",
            (name, email, phone, password_hash),
        )
        return cur.lastrowid


def find_user_by_identifier(identifier: str):
    with connection() as conn:
        return conn.execute(
            "SELECT * FROM users WHERE email = ? OR phone = ?",
            (identifier, identifier),
        ).fetchone()


def get_user_by_id(user_id: int):
    with connection() as conn:
        return conn.execute(
            "SELECT * FROM users WHERE id = ?", (user_id,)
        ).fetchone()


def update_profile(user_id: int, name, email, phone) -> None:
    with connection() as conn:
        conn.execute(
            "UPDATE users SET name = ?, email = ?, phone = ? WHERE id = ?",
            (name, email, phone, user_id),
        )


def set_avatar(user_id: int, avatar) -> None:
    with connection() as conn:
        conn.execute(
            "UPDATE users SET avatar = ? WHERE id = ?", (avatar, user_id)
        )


# ---------- محصولات ----------

_SORTS = {
    "price_asc": "price ASC",
    "price_desc": "price DESC",
    "rating": "rating DESC",
}


def _escape_like(text: str) -> str:
    return text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")


def _product_dict(row) -> dict:
    return {
        "id": row["id"],
        "name": row["name"],
        "category": row["category"],
        "price": row["price"],
        "rating": row["rating"],
        "description": row["description"],
        "specs": json.loads(row["specs"]),
        "image": row["image"],
        "store_links": json.loads(row["store_links"]),
    }


def list_products(q: str = "", category: str = "", sort: str = "") -> list:
    """هر کلمه‌ی جستجو باید توی نام، دسته یا توضیح محصول باشد."""
    where = []
    params = []

    if category:
        where.append("category = ?")
        params.append(category)

    for token in normalize_search(q).split():
        where.append("search_text LIKE ? ESCAPE '\\'")
        params.append(f"%{_escape_like(token)}%")

    sql = "SELECT * FROM products"
    if where:
        sql += " WHERE " + " AND ".join(where)
    sql += " ORDER BY " + _SORTS.get(sort, "position ASC")

    with connection() as conn:
        return [_product_dict(r) for r in conn.execute(sql, params).fetchall()]


def get_product(product_id: str):
    with connection() as conn:
        row = conn.execute(
            "SELECT * FROM products WHERE id = ?", (product_id,)
        ).fetchone()
    return _product_dict(row) if row else None