# نصب‌کننده‌ها

Installerهای موجود:

| پلتفرم | فایل | روش اجرا |
|---|---|---|
| Windows | `windows/Install-AT.ps1` | PowerShell؛ UI گرافیکی WPF، انتخاب شماره‌ای در ترمینال |
| macOS | `unix/install.sh` | `bash install.sh` |
| Ubuntu/Debian/Kali/Linux | `unix/install.sh` | `bash install.sh` |
| Termux | `termux/install.sh` | `bash install.sh` |

در هر اجرا، launcher منوی انتخاب مهارت‌ها را نمایش می‌دهد. `skills/` مخزن مهارت‌های قابل انتخاب است؛ Skill اصلی در ریشه نیز به صورت خودکار عضو فهرست است. مسیر نصب: `AT_SKILLS_HOME` یا مسیر پیش‌فرض `~/.at-github-intelligence/skills` (Termux در `$PREFIX/opt/at-github-intelligence/skills`).

برای دریافت آخرین ZIP از GitHub، متغیر `AT_GITHUB_REPOSITORY=owner/name` را تنظیم کنید. اگر شبکه/دسترسی موجود نباشد self-update اعلام می‌کند و نسخهٔ محلی باقی می‌ماند. قبل از جایگزینی فایل‌ها، بسته در پوشهٔ موقت استخراج و وجود `SKILL.md` کنترل می‌شود.

در بستهٔ source، installerها از فولدر محلی استفاده می‌کنند. نسخه‌های release باید ZIP کامل بسته را ضمیمه کنند تا نصب آنلاین/به‌روزرسانی کار کند.
