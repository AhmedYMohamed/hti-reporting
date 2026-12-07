# تقرير التسليم — نظام بلاغات HTI

## ملخص تنفيذي
تم تحويل النظام من نظام بلاغات وزارة الداخلية (MoI) إلى **نظام بلاغات المعهد العالي التكنولوجي بالعاشر من رمضان (HTI Campus Reporting)** عبر ريبوهين مستقلين:
- `hti-reporting` (Backend FastAPI + RAG + تطبيق Flutter)
- `hti-dashboard` (لوحة تحكم الويب للإدارة)

## ما تم إنجازه
- تحديث الهوية النصية والثوابت (`HTI`، 10 مبانٍ، 11 فئة، 4 فرق، 7 حالات، 4 أولويات).
- إزالة دور المحامي وFirebase/FCM بالكامل، وإضافة التسجيل بالرقم الجامعي + صورة الكارنيه + موافقة الإدارة/الأمن.
- توجيه البلاغات تلقائيًا حسب الفئة إلى الفريق المسؤول (`security`, `maintenance`, `cleaning`, `medical`) مع صلاحيات عضو الفريق ومشرف الفريق والإدارة.
- إضافة البلاغ المجهول، سجل الحالة (`ReportStatusHistory`)، وقاعدة التأخير (SLA 48 ساعة).
- تحديث مسار RAG لاستخدام `RAG_pipeline/Regulations/` وموديل `qwen2.5:7b` مع معالجة الفهرس الفارغ بأمان.
- إضافة ثيم Orbit Night (`app_tokens.dart`, `app_theme.dart`) و`SkeletonBox` و`PendingActivationScreen`.
- تجهيز ملفات التشغيل المحلي (`docker-compose.local.yml`, `.env.example`, `DEPLOY.md`).

## ما يحتاجه المستخدم قبل التشغيل الفعلي
1. وضع ملفات PDF الخاصة بلائحة المعهد داخل `RAG_pipeline/Regulations/` وتشغيل `python RAG_pipeline/rebuild_index.py`.
2. تعبئة `.env` من `.env.example` وتشغيل `docker compose -f docker-compose.local.yml up -d --build`.
