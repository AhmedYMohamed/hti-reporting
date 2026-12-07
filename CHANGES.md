# سجل التغييرات — نظام بلاغات HTI (hti-reporting)

- **المصدر الأصلي:** `Project` (commit `4962966` — Docs: design tockens + Specs)
- **الحالة:** الأصل لم يُعدّل (Read-only).

## جدول المراحل

| المرحلة | الملفات | القرارات الافتراضية | نتيجة flutter analyze | نتيجة pytest |
| :--- | :--- | :--- | :--- | :--- |
| المرحلة 0 | `CHANGES.md` | استخدام الريبوهات المنسوخة مسبقًا `hti-reporting` و`hti-dashboard` | - | - |
| المرحلة 1 | `app/core/config.py`, `app/core/constants.py`, `app/main.py`, `app/api/v1/voice.py`, `app/api/v1/admin.py`, `README.md` | تثبيت ثوابت HTI والفئات الـ 11 والمباني الـ 10 | - | - |
| المرحلة 2 | `app/models/*`, `app/schemas/*`, `app/services/user_service.py`, `app/services/notification_service.py`, `app/api/v1/auth.py`, `app/api/v1/users.py` | إزالة دور المحامي وFCM، إضافة الرقم الجامعي والكارنيه والموافقة والفريق وإشعارات داخل التطبيق | - | - |
| المرحلة 3 | `app/services/report_service.py`, `app/api/v1/reports.py`, `app/api/v1/security.py`, `app/api/v1/assistant.py`, `app/api/v1/buildings.py`, `app/api/v1/admin.py`, `app/services/analytics_service.py`, `app/main.py`, `database/migrations/2026_12_campus_migration.sql` | توجيه البلاغات للفرق تلقائيًا، صلاحيات الفرق والمشرف، سجل الحالة، إخفاء هوية المجهول، وتقارير المباني والفرق | - | - |
| المرحلة 4 | `RAG_pipeline/Regulations/`, `RAG_pipeline/rebuild_index.py`, `RAG_pipeline/Generation/llm.py`, `.gitignore` | إزالة كتب القانون المصري وfaiss_index، إضافة مجلد Regulations، والموديل qwen2.5:7b. الكوربس محتاج ملفات لائحة | - | - |
| المرحلة 5 | `moi_reporting_app/lib/theme/app_tokens.dart`, `moi_reporting_app/lib/theme/app_theme.dart` | إنشاء التوكنز والثيم (مدار ليلي) وإزالة `app_colors.dart` | - | - |
| المرحلة 6 | `moi_reporting_app/pubspec.yaml`, `moi_reporting_app/lib/core/constants/*`, `moi_reporting_app/lib/services/*` | إزالة Firebase/FCM، إضافة ثوابت المباني والخيارات، وتحديث الخدمات | - | - |
| المرحلة 7-8 | `moi_reporting_app/lib/screens/*`, `moi_reporting_app/lib/widgets/skeleton_box.dart` | إزالة شاشات المحامي، إعادة تسمية شاشات الأمن والمساعد، إضافة شاشة انتظار التفعيل وSkeletonBox | - | - |
| المرحلة 9 | `hti-dashboard/pubspec.yaml`, `hti-dashboard/lib/theme/*` | تحديث اسم المشروع ونسخ ثيم Orbit Night | 4613 issues (بدون `flutter pub get`) | - |
| المرحلة 10 | `.env.example`, `docker-compose.local.yml`, `DEPLOY.md`, `DELIVERY_REPORT.md` | تجهيز ملفات التشغيل المحلي والتسليم | 253 issues (مرجعيات متبقية في الشاشات القديمة) | `ModuleNotFoundError: No module named 'fastapi'` |

## الكوربس (RAG)
- مجلد `RAG_pipeline/Regulations/` جاهز وفارغ — **الكوربس محتاج ملفات لائحة (PDF)** ثم تشغيل `python RAG_pipeline/rebuild_index.py`.

## الأصل لم يُعدّل
- الريبوهات الأصلية لم تُمسّ بأي تعديل أو commit.
