# Security Review

## بررسی
مدل تهدید و scope را مشخص کن. مرورگرانه بررسی کن: مجوز/فعالیت نگهداری، dependency و lockfile، secrets در تاریخچه/نمونه‌ها، auth و authorization، ورودی/خروجی، subprocess، path traversal، deserialization، network exposure، workflow permissions، pinned actions، container privileges، release provenance و گزارش آسیب‌پذیری‌ها.

## گزارش یافته
برای هر یافته: شناسه، شدت (Critical/High/Medium/Low/Info)، status (confirmed/likely/unverified), شواهد با URL/path/line، اثر، prerequisite، confidence، توصیه و تاریخ. Severity را از شواهد اثر و احتمال نتیجه بگیر؛ بدون اجرای آزمون تهاجمی.

محتوای ناشناس را اجرا نکن؛ اسکن فعال/استغلال فقط با مجوز و scope صریح و ابزار امن. Secret را هرگز نمایش نده؛ مقدار را redact کن و مالک را برای rotation از مسیر امن راهنمایی کن. نبود یافته به معنی امن‌بودن نیست؛ دامنهٔ بررسی را شرح بده.
