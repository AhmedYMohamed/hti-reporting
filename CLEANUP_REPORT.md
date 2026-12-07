# تقرير التنظيف — نظام بلاغات HTI (`hti-reporting`)

- **الفرع:** `cleanup`
- **التاريخ:** 2026-12-07

## 1. الملفات المحذوفة

| الملف / المجموعة | الفئة | الدليل إنه مش مستخدم | الـ Commit |
| :--- | :--- | :--- | :--- |
| `.claude-flow/` (16 ملف) | مخلفات أدوات | ملفات حالة أدوات متتبعة في git | `cleanup: phase 3.1` |
| `__pycache__/*.pyc` (104 ملف) | مخلفات بناء | ملفات bytecode متتبعة في git | `cleanup: phase 3.1` |
| `moi_reporting_app/Get`, `Run`, `publish_config.json` | ملفات 0 بايت | فارغة وغير مقروءة من أي سكربت | `cleanup: phase 3.1` |
| `AutoRecovery save of MoI_Graduation_Report (1) (1).docx` | ملفات ثنائية | نسخة استرجاع Word | `cleanup: phase 3.2` |
| `RAG_pipeline/Generation/WhatsApp Ptt ... .mp3` | ملفات ثنائية | ملف صوتي غير مستخدم | `cleanup: phase 3.2` |
| `moi_reporting_app/flutter_01.png` | ملفات ثنائية | لقطة شاشة غير مستخدمة | `cleanup: phase 3.2` |
| `smart_image_platform.dart`, `smart_image_stub.dart`, `smart_image_web.dart` | Dart ميت | بحث `Select-String` في `lib/` أرجع 0 مراجع | `cleanup: phase 3.3` |
| `app/services/speech_service.py`, `voice.py` | Python ميت | `speech_service.py` 0 بايت، `voice.py` سكربت Jupyter | `cleanup: phase 3.4` |
| `tests/test_api.py`, `tests/test_api_admin.py` | اختبارات فارغة | ملفات 0 بايت | `cleanup: phase 3.4` |
| `database/deploy_azure_sql.sql` | تكرار | نسخة أقدم (193 سطر مقابل 232 في الجذر) | `cleanup: phase 3.5` |

## 2. قائمة "مش متأكد" (لم تُحذف)

| الملف / المجلد | سبب الشك | المطلوب التأكد منه |
| :--- | :--- | :--- |
| `MOI-data-factory/`, `moi-adf-3074/`, `moi-df/` | نسخ متعددة لـ Azure Data Factory | تحديد النسخة المعتمدة غير `moi-df/` |
| `factory/`, `linkedService/`, `pipeline/`, `trigger/`, `dataset/` | مخرجات نشر ADF | التأكد من حاجتها عند النشر على Azure |
| `database/alter_db*.py`, `database/migrate_*.sql`, `database/shema.sql` | ملفات تاريخية | الاحتفاظ بها كمرجع أو نقلها لـ `database/archive/` |
| `update_adf.py`, `setup_azure.ps1`, `build.sh`, `buildFlutter.sh`, `init.sh`, `start.sh`, `startup.sh` | سكربتات تشغيل/نشر | مراجعة استخدامها في بيئة النشر |
| `.mcp.json`, `.devcontainer/` | إعدادات بيئة تطوير | قرار المطور |

## 3. نتائج التحقق
- `docker compose -f docker-compose.local.yml config -q`: **نجح** (`exit code 0`).
- البحث عن أسماء الملفات المحذوفة في `app/` و`moi_reporting_app/lib/`: **0 مراجع مكسورة**.
- `python -c "import app.main"` و`python -m pytest -q`: `ModuleNotFoundError: No module named 'fastapi'` في بيئة بايثون الحالية.
- `flutter analyze` في `moi_reporting_app` و`hti-dashboard`: 253 issue في `moi_reporting_app` (مراجع شاشات قديمة)، و4613 issue في `hti-dashboard` (لعدم تشغيل `flutter pub get`).

## 4. الخطوة التالية
1. مراجعة [FILE_MAP.md](file:///d:/HTI%20System/hti-reporting/FILE_MAP.md) و[DATABASE_SETUP.md](file:///d:/HTI%20System/hti-reporting/DATABASE_SETUP.md).
2. اتخاذ قرار بشأن قائمة "مش متأكد".
