# دليل التشغيل والنشر — نظام بلاغات HTI

## 1. التشغيل المحلي (المسار الأساسي)

1. انسخ `.env.example` إلى `.env` وحدّث القيم المطلوبة.
2. شغّل قاعدة البيانات والـ API:
   ```bash
   docker compose -f docker-compose.local.yml up -d --build
   ```
3. ضع ملفات لائحة المعهد (PDF) داخل `RAG_pipeline/Regulations/` ثم شغّل:
   ```bash
   python RAG_pipeline/rebuild_index.py
   ```
4. شغّل بيانات التجربة:
   ```bash
   python seed_data.py ./image.png
   ```
5. شغّل تطبيق الموبايل:
   ```bash
   cd moi_reporting_app
   flutter run
   ```
6. لبناء داشبورد الويب (`hti-dashboard`):
   ```bash
   cd ../hti-dashboard
   flutter build web
   ```

---

## 2. Azure (اختياري)

للنشر على Azure عند الحاجة:
- **Resource Group**: `az group create --name rg-hti-reporting --location eastus`
- **Azure SQL + Key Vault + App Service** للـ API (`hti-reporting`).
- **Azure Static Web Apps** للداشبورد (`hti-dashboard/build/web`).
- **Azure Data Factory**: قوالب الـ ARM موجودة في `MOI-data-factory/`.
