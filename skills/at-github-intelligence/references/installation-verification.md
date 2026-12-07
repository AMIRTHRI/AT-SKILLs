# Installation and Verification

## قالب هر محیط
OS و نسخهٔ هدف؛ پیش‌نیازها؛ منبع رسمی؛ مراحل نصب؛ پیکربندی و محل secret امن؛ دستور اجرا؛ smoke test؛ نتیجهٔ مورد انتظار؛ پاک‌سازی و رفع خطا. هر فرمان را برچسب بزن: مستندشده یا واقعاً اجرا/تأییدشده.

## ماتریس پلتفرم
- Windows: PowerShell، نسخهٔ Python/runtime و ابزارهای native.
- Ubuntu/Debian/Kali: نسخه و package manager مشخص؛ دستورات distro-specific را تعمیم نده.
- WSL2: تفاوت filesystem و networking، نصب در distro، سازگاری Windows interop.
- Docker: image/tag، معماری، port، volume، user، env، health check و persistence.

پشتیبانی رسمی و سازگاری استنباطی را تفکیک کن. نصب dependency را در virtual environment/container انجام بده. از دستورهایی با download-and-execute مستقیم یا privilege بی‌دلیل پرهیز کن. نسخهٔ mutable را به‌روز و منبع را پیوند بده.

## راستی‌آزمایی
Smoke test را از README/tests بگیر؛ خروجی امن و کوتاه را ثبت کن. اسرار را حذف کن. اگر محیط در دسترس نیست، دستور مستندشده را ارائه بده و صریحاً بگو اجرا نشده است.
