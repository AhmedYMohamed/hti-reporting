# دليل إعداد وتشغيل قاعدة البيانات — نظام بلاغات HTI

## 1. جرد ملفات قاعدة البيانات

| الملف | النوع | الهدف | ينفع على قاعدة جديدة؟ | ملاحظات / ميتشغّلش ليه؟ |
| :--- | :--- | :--- | :--- | :--- |
| `database/scripts/schema_ops.sql` | Schema (Ops) | إنشاء جداول التشغيل (`dbo`) | نعم | — |
| `database/scripts/schema_analytics.sql` | Schema (Analytics) | إنشاء جداول التحليلات (`hot`/`cold`) | نعم | اختياري إذا لم تُفعّل التحليلات |
| `database/deploy_schemas.py` | Script | تنفيذ سكربتات الـ schemas عبر Python | نعم | يتطلب متغيرات اتصال صحيحة |
| `deploy_azure_sql.sql` | ETL / Views | إنشاء `ETL_Watermark` وViews خاصة بـ ADF | نعم | اختياري للتشغيل المحلي |
| `database/migrations/2026_12_campus_migration.sql` | Migration | ترحيل القاعدة لهوية HTI (idempotent) | نعم | يُستخدم على Azure أو قواعد قائمة |
| `app/main.py` (lifespan) | Auto-Migration | `create_all` + بلوك `IF NOT EXISTS` عند الإقلاع | نعم | يعمل تلقائيًا مع تشغيل الـ API |
| `seed_data.py` | Seed | إدخال المباني الـ 10 + حسابات التجربة + بلاغات | نعم | يُشغّل بعد أول إقلاع للـ API |
| `database/shema.sql` | Schema قديم | نسخة قديمة غير متوافقة | **لا** | ينشئ `ReportAnalytics` بدل `Fact_Reports` وينقصه أعمدة HTI |
| `database/alter_db.py`, `alter_db_lawyer.py`, `alter_db_officer.py` | One-off قديم | تعديلات تاريخية سابقة | **لا** | التغييرات مدمجة في `app/main.py`، وتشغيلها على قاعدة جديدة قد يفشل |
| `database/migrate_add_hashedNationalId.sql`, `migrate_add_report_columns.sql` | One-off قديم | ترحيلات تاريخية سابقة | **لا** | مدمجة في `app/main.py` و`2026_12_campus_migration.sql` |

---

## 2. ترتيب التشغيل من الصفر على SQL Server محلي

1. تشغيل حاوية SQL Server:
   ```bash
   docker compose -f docker-compose.local.yml up -d db
   ```
   - المتوقع: الحاوية تعمل. انتظر ظهور `SQL Server is now ready for client connections` في `docker logs -f <container>`.
2. إنشاء قاعدة `hti_ops` (و`hti_analytics` اختياريًا):
   ```sql
   CREATE DATABASE hti_ops;
   CREATE DATABASE hti_analytics;
   ```
3. تشغيل `database/scripts/schema_ops.sql` على `hti_ops`.
4. (اختياري) تشغيل `database/scripts/schema_analytics.sql` على `hti_analytics`.
5. (اختياري) تشغيل `deploy_azure_sql.sql` على `hti_ops` لتهيئة `ETL_Watermark` وViews الـ ADF.
6. تشغيل الـ API لأول مرة لتنفيذ `create_all` والـ migrations التلقائية:
   ```bash
   uvicorn app.main:app --reload
   ```
7. إدخال بيانات التجربة:
   ```bash
   python seed_data.py ./image.png
   ```
8. تحقق سريع:
   ```sql
   SELECT COUNT(*) FROM dbo.Report;
   SELECT code FROM dbo.Building;
   SELECT TOP 1 * FROM dbo.[User];
   ```

---

## 3. متعملش ده
- **لا تشغّل** `database/shema.sql` (باگ أسماء جداول التحليلات ونقص الأعمدة).
- **لا تشغّل** `alter_db*.py` أو `migrate_*.sql` على قاعدة جديدة.
- **لا تشغّل** سكربتات `analytics` على قاعدة `hti_ops` أو العكس.

---

## 4. إزاي تضيف Migration جديدة
المشروع لا يستخدم Alembic. لإضافة عمود أو جدول جديد:
1. أضف التعديل في SQLAlchemy model داخل `app/models/`.
2. أضف بلوك `IF NOT EXISTS (...)` idempotent داخل `app/main.py` (lifespan).
3. أضف نفس التعديل كملف `.sql` مرآة داخل `database/migrations/`.
