# سجل التغييرات — نظام بلاغات HTI (hti-reporting)

- **المصدر الأصلي:** `Project` (commit `4962966` — Docs: design tockens + Specs)
- **الحالة:** الأصل لم يُعدّل (Read-only).

## جدول المراحل

| المرحلة | الملفات | القرارات الافتراضية | نتيجة flutter analyze | نتيجة pytest |
| :--- | :--- | :--- | :--- | :--- |
| المرحلة 0 | `CHANGES.md` | استخدام الريبوهات المنسوخة مسبقًا `hti-reporting` و`hti-dashboard` | - | - |
| المرحلة 1 | `app/core/config.py`, `app/core/constants.py`, `app/main.py`, `app/api/v1/voice.py`, `app/api/v1/admin.py`, `README.md` | تثبيت ثوابت HTI والفئات الـ 11 والمباني الـ 10 | - | - |
| المرحلة 2 | `app/models/*`, `app/schemas/*`, `app/services/user_service.py`, `app/services/notification_service.py`, `app/api/v1/auth.py`, `app/api/v1/users.py` | إزالة دور المحامي وFCM، إضافة الرقم الجامعي والكارنيه والموافقة والفريق وإشعارات داخل التطبيق | - | - |
