import logging
import os
from typing import Literal

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from openai import OpenAI
from pydantic import BaseModel, Field

from demo import demo_reply

load_dotenv()

API_KEY = os.getenv("DEEPSEEK_API_KEY")
BASE_URL = os.getenv("DEEPSEEK_BASE_URL", "https://api.deepseek.com")
MODEL = os.getenv("DEEPSEEK_MODEL", "deepseek-flash")

client = OpenAI(api_key=API_KEY, base_url=BASE_URL) if API_KEY else None

# حالت نمایشی: وقتی AI_MODE=demo باشد یا کلیدی نباشد، پاسخ‌های آماده می‌دهد.
USE_DEMO = os.getenv("AI_MODE", "deepseek").lower() == "demo" or client is None

logger = logging.getLogger("yar-kharid")

app = FastAPI(title="Yar Kharid API")

# برای توسعه همه‌ی مبداها مجازند؛ موقع انتشار باید محدود شود.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class ChatMessage(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=2000)


class ChatRequest(BaseModel):
    messages: list[ChatMessage] = Field(min_length=1)
    username: str = Field(default="", max_length=50)


class ChatResponse(BaseModel):
    reply: str


def build_system_prompt(username: str) -> str:
    prompt = (
        "تو «یار خرید» هستی، دستیار هوشمند خرید به زبان فارسی. "
        "به کاربر کمک می‌کنی محصول مناسب پیدا کند، گزینه‌ها را مقایسه کند "
        "و بر اساس بودجه‌اش پیشنهاد بدهد. "
        "پاسخ‌ها کوتاه، دوستانه و مفید باشند. "
        "اگر از قیمت یا مشخصات دقیقی مطمئن نیستی، صادقانه بگو و "
        "کاربر را برای قیمت نهایی به فروشگاه ارجاع بده."
    )
    name = username.strip()
    if name:
        prompt += f" نام کاربر «{name}» است؛ گاهی او را با نام صدا بزن."
    return prompt


@app.get("/health")
def health():
    return {"status": "ok", "mode": "demo" if USE_DEMO else "deepseek"}


@app.post("/chat", response_model=ChatResponse)
def chat(req: ChatRequest):
    if USE_DEMO:
        last_user = next(
            (m.content for m in reversed(req.messages) if m.role == "user"), ""
        )
        return ChatResponse(reply=demo_reply(last_user, req.username))

    messages = [{"role": "system", "content": build_system_prompt(req.username)}]
    messages += [m.model_dump() for m in req.messages[-20:]]

    try:
        response = client.chat.completions.create(model=MODEL, messages=messages)
    except Exception:
        logger.exception("DeepSeek request failed")
        raise HTTPException(status_code=502, detail="خطا در ارتباط با سرویس هوش مصنوعی")

    return ChatResponse(reply=response.choices[0].message.content or "")