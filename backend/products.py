from typing import Optional

from fastapi import APIRouter, HTTPException, Query
from pydantic import BaseModel

import db

router = APIRouter(prefix="/products", tags=["products"])


class ProductOut(BaseModel):
    id: str
    name: str
    category: str
    price: int
    rating: float
    description: str
    specs: dict[str, str]
    image: Optional[str] = None
    store_links: dict[str, str] = {}


@router.get("", response_model=list[ProductOut])
def list_products(
    q: str = Query("", max_length=100),
    category: str = Query("", max_length=50),
    sort: str = Query("", max_length=20),
):
    """sort: price_asc، price_desc یا rating (بدون مقدار یعنی ترتیب پیش‌فرض)."""
    return db.list_products(q, category, sort)


@router.get("/{product_id}", response_model=ProductOut)
def get_product(product_id: str):
    product = db.get_product(product_id)
    if product is None:
        raise HTTPException(status_code=404, detail="محصول پیدا نشد")
    return product