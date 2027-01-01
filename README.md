# یار خرید · Yar Kharid

**دستیار هوشمند خرید (فارسی، راست‌چین)**: پیشنهاد محصول، مقایسه و رفتن به فروشگاه‌ها، با اپ فلاتر (وب و اندروید) و بک‌اند FastAPI.

A Persian (RTL) shopping-assistant app built with **Flutter** and **FastAPI**: browse a product catalog with Persian-aware search, compare products, save favorites, chat with an assistant that knows the catalog, and jump to stores to buy.

🔗 **Live demo:** https://mitra-mottaghi.github.io/yar-kharid/

| | |
|---|---|
| Demo account | `demo@yarkharid.app` |
| Password | `Demo12345` |

> The backend runs on a free tier: after ~15 minutes of inactivity it sleeps, so the **first request can take up to a minute** (the app shows a "server is waking up" banner). Data such as new accounts and uploaded photos resets whenever the server restarts; the demo account is recreated automatically.

## Features

- **Accounts:** register and login with phone or email, strict validation (client and server), persistent session, automatic return to login when the session expires
- **Profile:** edit name, email and phone (saved on the server), upload a profile photo
- **Catalog:** products served by the API, Persian-aware search (handles Arabic/Persian letters, digits and half-spaces), category filter, sorting
- **Product page:** specs, price, rating, favorites, side-by-side comparison (up to 3), links to Digikala, Torob, Technolife and Emalls
- **Assistant:** chat that knows the catalog (budget, category, cheapest, comparisons); login required and rate-limited
- **UX:** onboarding, dark mode, RTL layout, loading/error states with retry, sticky assistant button

## Architecture

```mermaid
flowchart LR
    A["Flutter app<br/>Web · Android"] -->|"HTTPS + JWT"| B["FastAPI backend"]
    B --> C[("SQLite")]
    B --> D["Product catalog"]
    B -->|"AI_MODE=deepseek"| E["DeepSeek API"]
    B -->|"AI_MODE=demo"| F["Catalog-based<br/>rule assistant"]
```

- **Frontend:** Flutter 3.50 (Material 3, `material_ui`), no state-management package (plain `ValueNotifier`s), `http`, `shared_preferences`, `image_picker`
- **Backend:** FastAPI, SQLite (stdlib `sqlite3`), PyJWT, scrypt password hashing
- **Hosting:** backend on Render (free), web app on GitHub Pages, CI on GitHub Actions

## Security notes

- Passwords hashed with **scrypt** (per-user salt); sessions are signed **JWTs** (7 days)
- **Rate limits:** login 8 failed attempts / 5 min (per IP + account), register 10 / hour per IP, chat 10 / min per user
- Server-side validation for every input; login takes the same time whether or not the account exists
- **Uploads:** content sniffing (JPG/PNG/WEBP only), 2 MB limit, random file names
- CORS allow-list via `CORS_ORIGINS`; secrets only in environment variables (`.env` is git-ignored)

## API overview

| Method | Path | Auth | Purpose |
|---|---|---|---|
| POST | `/auth/register` | – | create account |
| POST | `/auth/login` | – | get token |
| GET / PUT | `/me` | ✔ | read / update profile |
| POST | `/me/avatar` | ✔ | upload profile photo |
| GET | `/products` | – | list (`q`, `category`, `sort`) |
| GET | `/products/{id}` | – | product detail |
| POST | `/chat` | ✔ | ask the assistant |
| GET | `/health` | – | service status |

## Run locally

**Backend** (Python 3.13):

```bash
cd backend
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt
cp .env.example .env        # then set JWT_SECRET
python3 -c "import secrets; print(secrets.token_hex(32))"   # use as JWT_SECRET
uvicorn main:app --reload
```

**App** (Flutter 3.50+):

```bash
cd app
flutter pub get
flutter run -d chrome                                        # uses http://127.0.0.1:8000
flutter run -d chrome --dart-define=API_URL=https://yar-kharid-1.onrender.com   # use the hosted API
```

Or start both with `./run-dev.sh`.

**Tests:** `cd backend && python -m pytest -q` (22 tests: auth, limits, profile, avatar, chat, products, validation)

### Environment variables (backend)

| Name | Meaning |
|---|---|
| `JWT_SECRET` | required, long random string |
| `AI_MODE` | `demo` (default behaviour without a key) or `deepseek` |
| `DEEPSEEK_API_KEY`, `DEEPSEEK_BASE_URL`, `DEEPSEEK_MODEL` | LLM settings (OpenAI-compatible client) |
| `CORS_ORIGINS` | comma-separated allowed origins (empty = all, dev only) |
| `DEMO_ACCOUNT` | `1` creates the demo account on startup |

## CI

- **Backend tests** on every backend change
- **Web deploy** to GitHub Pages on every app change
- **Android APK** build (debug-signed release APK as a build artifact; set the `API_URL` repository variable to point it at a hosted backend)

## Project structure

```
app/        Flutter app (features/, core/)
backend/    FastAPI service (main.py, db.py, products.py, tests/)
.github/    CI workflows
```

## Known limitations

- The assistant currently runs in **demo mode** (rule-based, but driven by the real catalog). The DeepSeek integration is implemented, but I have not verified it end-to-end with a live key.
- Favorites, comparison list and chat history live in memory only.
- The catalog has 8 sample products with sample prices; product photos are temporary placeholders.
- Free-tier hosting: cold starts and non-persistent data (see above). SQLite is fine for a demo; a production version would use PostgreSQL and object storage.
- No Flutter widget tests yet; no iOS build (requires macOS), though the web app installs on iPhone via "Add to Home Screen".
