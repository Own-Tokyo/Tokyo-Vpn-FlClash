# راهنمای ساده: از صفر تا APK امضاشده (Tokyo Vpn بر پایه‌ی FlClash)

> نکته‌ی مهم: این پروژه روی سیستم من کامپایل و تست نشده. اولین بیلد در GitHub ممکن است خطا بدهد. اگر داد، لاگ را برای من بفرست.
> بیلد این پروژه سنگین است (هسته‌ی Rust و کتابخانه‌ی Go). معمولاً ۳۰ تا ۶۰ دقیقه طول می‌کشد.

## ۱) ساخت ریپو در GitHub
1. وارد `github.com/Own-Tokyo` شو و ریپوی جدید **Tokyo-Vpn-FlClash** را بساز (Public، بدون README).
2. zip را باز کن و داخل پوشه‌ی `Tokyo-Vpn-FlClash` ترمینال را باز کن:

```bash
git init -b main
git add .
git commit -m "Tokyo Vpn (FlClash fork): first commit"
git remote add origin https://github.com/Own-Tokyo/Tokyo-Vpn-FlClash.git
git push -u origin main
```
(آپلود از مرورگر برای این تعداد فایل مناسب نیست. اگر Git نداری، GitHub Desktop هم همین کار را می‌کند.)

## ۲) اول APK آزمایشی (بدون کلید)
**Actions → Android test APK (no key) → Run workflow.** بعد از موفقیت، پایین صفحه‌ی اجرا در **Artifacts** فایل `tokyo-vpn-test-apk` را دانلود کن. برای گوشی‌های جدید APK نوع `arm64` را نصب کن.

## ۳) ساخت کلید امضا (فقط یک‌بار، بعد از اینکه آزمایشی کار کرد)
```bash
keytool -genkeypair -v -keystore tokyo.jks -alias tokyo -keyalg RSA -keysize 2048 -validity 10000
```
**فایل `tokyo.jks` و رمزها را در دو جای امن نگه دار.** اگر گم شود، دیگر نمی‌توانی آپدیت برای کاربران قبلی بدهی. هرگز داخل ریپو نگذار.

تبدیل به متن base64:
- Linux: `base64 -w0 tokyo.jks`
- Mac: `base64 -i tokyo.jks`
- Windows (PowerShell): `[Convert]::ToBase64String([IO.File]::ReadAllBytes("tokyo.jks"))`

## ۴) Secretها
**Settings → Secrets and variables → Actions → New repository secret** با همین چهار اسم:

| اسم | مقدار |
| --- | --- |
| `KEYSTORE_BASE64` | متن بلند مرحله‌ی قبل |
| `KEYSTORE_PASSWORD` | رمز keystore |
| `KEY_ALIAS` | `tokyo` |
| `KEY_PASSWORD` | رمز کلید |

## ۵) APK امضاشده
**Actions → Android release (signed) → Run workflow.** برای Release با لینک دانلود: `git tag v1.0.0 && git push origin v1.0.0`.
نکته: APK آزمایشی و APK امضاشده امضای متفاوت دارند و روی هم نصب نمی‌شوند. اولی را پاک کن.

## ویندوز
برای نسخه‌ی ویندوز، **Actions → Windows build (installer and zip) → Run workflow.** بعد از پایان (حدود ۳۰ تا ۶۰ دقیقه) در **Artifacts** فایل `tokyo-vpn-windows` را دانلود کن. داخلش فایل نصب `.exe` و نسخه‌ی zip (پرتابل) هست.
- فایل امضای دیجیتال ندارد، پس Windows ممکن است هنگام اولین اجرا هشدار SmartScreen بدهد («More info» ← «Run anyway»).
- پوشه‌ی نصب و نام فایل اجرایی عمداً `FlClash` مانده‌اند، چون کد برنامه به همین مسیر وابسته است. اسم برنامه، پنجره و میانبر «Tokyo Vpn» است.
- برای Release با لینک دانلود، همان tag (`v1.0.0`) هر دو workflow را (اندروید و ویندوز) اجرا می‌کند و فایل‌ها را به یک Release اضافه می‌کند.

## ۶) هفتگی
workflow به اسم **Core watch** هر دوشنبه بررسی می‌کند هسته (concord) و UI (prism_ui) در سورس اصلی جلو رفته‌اند یا نه و یک Issue باز می‌کند. چیزی را خودکار عوض نمی‌کند. آپدیت هسته‌ی Rust ممکن است به تغییر کد اپ نیاز داشته باشد، پس دستی و با تست انجام می‌شود.

## ۷) اگر ارور داد
در Actions روی اجرای قرمز بزن، روی مرحله‌ی قرمز کلیک کن و ۴۰ تا ۵۰ خط آخر لاگ را برای من بفرست. فقط فایل‌های لازم را دوباره می‌دهم.
