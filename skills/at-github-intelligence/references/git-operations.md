# Safe Git Operations

## مجاز در حالت پیش‌فرض
`git status`, `git log`, `git diff`, `git show`, `git remote -v` و خواندن refs. از پیش از هر تغییر، branch، worktree، remote و وضعیت تغییرات کاربر را بررسی کن.

## تغییرات درخواست‌شده
فقط در repo/worktree درست و با scope صریح کاربر. تغییرات را محدود نگه‌دار، diff را بازبینی کن، secret را جستجو/حذف ایمن کن و نتیجه را خلاصه کن. هرگز تغییرات موجود کاربر را overwrite نکن.

## تأیید صریح لازم
حذف branch/repository/file، `reset --hard`, `clean -fd`, force push، rewrite history، push، انتشار release، تغییر permission/visibility، انتقال ownership یا هر اقدام برگشت‌ناپذیر. قبل از اجرا دقیقاً target و اثر را نشان بده و تأیید همان عمل را بگیر.

هرگز token را در remote URL ذخیره نکن. از credential helper امن و کمترین دسترسی استفاده کن. این Skill مخزن GitHub را بدون درخواست صریح تغییر نمی‌دهد.
