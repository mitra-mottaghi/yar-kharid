#!/usr/bin/env bash
# بک‌اند و اپ را با هم اجرا می‌کند؛ با بستن اپ (q) بک‌اند هم بسته می‌شود.
ROOT="$(cd "$(dirname "$0")" && pwd)"

cd "$ROOT/backend" || exit 1
source .venv/bin/activate
uvicorn main:app --reload &
BACK_PID=$!
trap 'kill $BACK_PID 2>/dev/null' EXIT

cd "$ROOT/app" || exit 1
flutter run -d chrome --web-port=5000
