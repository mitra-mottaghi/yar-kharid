PHONE = "09123456789"
PASSWORD = "abc12345"


def register(client, name="میترا", identifier=PHONE, password=PASSWORD):
    return client.post(
        "/auth/register",
        json={"name": name, "identifier": identifier, "password": password},
    )


def token_for(client, identifier=PHONE, name="میترا"):
    res = register(client, name=name, identifier=identifier)
    assert res.status_code == 201, res.text
    return res.json()["token"]


def auth(token):
    return {"Authorization": f"Bearer {token}"}


# ---------- سلامت و حساب کاربری ----------


def test_health(client):
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["mode"] == "demo"


def test_register_and_me(client):
    res = register(client)
    assert res.status_code == 201
    token = res.json()["token"]

    me = client.get("/me", headers=auth(token))
    assert me.status_code == 200
    assert me.json()["name"] == "میترا"
    assert me.json()["phone"] == PHONE


def test_register_duplicate_is_rejected(client):
    assert register(client).status_code == 201
    assert register(client).status_code == 409


def test_register_validation(client):
    assert register(client, identifier="0912").status_code == 422
    assert register(client, password="12345678").status_code == 422
    assert register(client, password="abc123").status_code == 422
    assert register(client, name="a1").status_code == 422


def test_register_accepts_persian_digits(client):
    res = register(client, identifier="۰۹۱۲۳۴۵۶۷۸۹")
    assert res.status_code == 201
    assert res.json()["user"]["phone"] == PHONE


def test_login_success_and_wrong_password(client):
    register(client)

    ok = client.post(
        "/auth/login", json={"identifier": PHONE, "password": PASSWORD}
    )
    assert ok.status_code == 200
    assert ok.json()["user"]["name"] == "میترا"

    bad = client.post(
        "/auth/login", json={"identifier": PHONE, "password": "abc12346"}
    )
    assert bad.status_code == 401


def test_login_rate_limit(client):
    register(client)
    wrong = {"identifier": PHONE, "password": "abc12346"}

    for _ in range(8):
        assert client.post("/auth/login", json=wrong).status_code == 401

    assert client.post("/auth/login", json=wrong).status_code == 429
    # حتی رمز درست هم تا پایان قفل پذیرفته نمی‌شود
    good = {"identifier": PHONE, "password": PASSWORD}
    assert client.post("/auth/login", json=good).status_code == 429


def test_me_requires_login(client):
    assert client.get("/me").status_code == 401


def test_profile_update_and_duplicate_email(client):
    token_a = token_for(client, "09120000001", "علی")
    token_b = token_for(client, "09120000002", "رضا")

    res = client.put(
        "/me",
        headers=auth(token_a),
        json={"name": "علی احمدی", "email": "ali@example.com", "phone": "09120000001"},
    )
    assert res.status_code == 200
    assert res.json()["email"] == "ali@example.com"
    assert res.json()["name"] == "علی احمدی"

    dup = client.put(
        "/me",
        headers=auth(token_b),
        json={"name": "رضا", "email": "ali@example.com", "phone": "09120000002"},
    )
    assert dup.status_code == 409


def test_avatar_upload(client):
    token = token_for(client)

    png = b"\x89PNG\r\n\x1a\n" + b"0" * 32
    res = client.post(
        "/me/avatar",
        headers=auth(token),
        files={"file": ("a.png", png, "image/png")},
    )
    assert res.status_code == 200
    assert res.json()["avatar_url"].startswith("/uploads/avatars/")

    bad = client.post(
        "/me/avatar",
        headers=auth(token),
        files={"file": ("a.txt", b"hello", "text/plain")},
    )
    assert bad.status_code == 415


# ---------- چت ----------


def test_chat_requires_login(client):
    res = client.post(
        "/chat", json={"messages": [{"role": "user", "content": "سلام"}]}
    )
    assert res.status_code == 401


def test_chat_demo_uses_name_and_catalog(client):
    token = token_for(client)
    res = client.post(
        "/chat",
        headers=auth(token),
        json={"messages": [{"role": "user", "content": "ارزان‌ترین گوشی چیه؟"}]},
    )
    assert res.status_code == 200
    reply = res.json()["reply"]
    assert reply.startswith("میترا")
    assert "Redmi 13" in reply


def test_chat_rate_limit(client):
    token = token_for(client)
    body = {"messages": [{"role": "user", "content": "سلام"}]}

    for _ in range(10):
        assert client.post("/chat", headers=auth(token), json=body).status_code == 200

    assert client.post("/chat", headers=auth(token), json=body).status_code == 429


# ---------- محصولات ----------


def test_products_list_and_search(client):
    assert len(client.get("/products").json()) == 8

    phones = client.get("/products", params={"q": "گوشی"}).json()
    assert len(phones) == 3

    laptops = client.get("/products", params={"q": "لپ تاپ"}).json()
    assert len(laptops) == 2


def test_products_category_and_sort(client):
    items = client.get(
        "/products", params={"category": "لوازم خانگی", "sort": "price_asc"}
    ).json()
    assert len(items) == 2
    assert items[0]["id"] == "p7"
    assert items[0]["price"] <= items[1]["price"]


def test_product_detail_and_not_found(client):
    res = client.get("/products/p3")
    assert res.status_code == 200
    assert "iPhone 15" in res.json()["name"]

    assert client.get("/products/zzz").status_code == 404
