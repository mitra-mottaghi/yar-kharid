import sqlite3
from contextlib import contextmanager
from pathlib import Path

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