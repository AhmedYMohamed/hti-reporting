# HTI Reports: تعليمات التنفيذ لـ Antigravity

نظام بلاغات للمعهد العالي التكنولوجي بالعاشر من رمضان (HTI). طالب بيبلّغ عن مشكلة، وأمن الجامعة / الإدارة بيستقبل ويتابع ويقفل.
الاتجاه البصري: **مدار ليلي (Orbit Night)**. اللغة: عربي مصري، **RTL** في كل مكان.

## 0. قواعد عامة (التزم بيها في كل شاشة)

- **المنصة:** Flutter، Material 3 (`useMaterial3: true`) مع Theme مخصص بالكامل. ممنوع استخدام ألوان أو أشكال Material الافتراضية.
- **الاتجاه:** `Directionality(textDirection: TextDirection.rtl)` على مستوى `MaterialApp` + `locale: Locale('ar','EG')`. الأيقونات الاتجاهية (back, send) لازم تتعكس. أيقونة الرجوع بتشاور يمين (`>`). أيقونة الإرسال بتتعكس أفقيًا.
- **الخط:** `Noto Kufi Arabic` (أوزان 500/600/700). حطه كـ asset في `assets/fonts/` وعرّفه في `pubspec.yaml`.
- **الأرقام:** أرقام هندية عربية (٠١٢٣…) عن طريق `intl` بـ `ar_EG`.
- **القيم:** كل الألوان والمقاسات والـ radius والظلال من `design_tokens.json` ومتحولة لـ `lib/core/theme/tokens.dart` (ThemeExtension). ممنوع hardcode لأي قيمة في الـ widgets.
- **الأيقونات:** SVG من `assets/icons/ic_*.svg` عبر `flutter_svg`، مقاس 24، stroke 1.8، لون `currentColor` (بيتلوّن بـ `ColorFilter`). الشكل: خطوط مستديرة الأطراف، مفيش fill. ممنوع Material Icons.
- **الأدوار:** `student` و `security` و `admin`. دور المحامي اتلغى خالص ومفيش أي أيقونة ميزان.
- **اللوجو:** `assets/hti_logo.jpeg` (دقة صغيرة، استبدله بـ vector لما يتوفر) داخل دايرة بحد تركواز 3px.
- **المحتوى التجريبي:** نصوص اللائحة في شات المساعد تجريبية، مش نص لائحة حقيقي.
- **الـ touch target:** 44px على الأقل.
- **التباين:** النص الأساسي `#181D38` على `#F3F5FA` أو أبيض. الأصفر `#FFF200` للنقاط والأفاتار بس، ممنوع نص أصفر على خلفية فاتحة.

## 1. الهيكل

```
lib/
  core/theme/{tokens.dart,app_theme.dart}
  core/widgets/{orbit_hero.dart,status_badge.dart,report_card.dart,primary_button.dart,hti_field.dart,hti_chip.dart,bottom_nav.dart,skeleton.dart,stagger_list.dart,pressable.dart}
  features/auth/  features/home/  features/report_new/  features/report_detail/
  features/assistant/  features/history/  features/security_console/  features/admin_dashboard/
```

الـ Navigation: `go_router` مع `CustomTransitionPage` (انظر قسم الحركة).
الـ bottom nav للطالب: الرئيسية، السجل، [FAB إبلاغ]، المساعد، الملف. الـ FAB ثابت في النص ومرفوع 26px.

## 2. المكونات المشتركة

**OrbitHero:** خلفية `LinearGradient` (160°، `#181D38` → `#2B296A`)، حواف سفلية radius 32. جواها دايرتين بحد 1.5px أبيض شفافية 14% و10% (الأولى 300px، الثانية 220px، مركزهم تقريبًا يسار-فوق). على القوس الخارجي نقطة صفراء `#FFF200` قطرها 10px بتوهّج (`BoxShadow` blur 14). النقطة بتتحرك (قسم الحركة). ملف مرجعي: `assets/illustrations/orbit_hero.svg`. ارتفاعات: login 330، home 262، console 236، assistant 124.

**StatusBadge:** pill، 11px/600، padding 4×10. ألوان من `color.status.*`:
جديد / قيد المراجعة / قيد التنفيذ / تم الحل / مرفوض.

**ReportCard:** كارت أبيض radius 20، حد `#E6EAF1`، padding 14: أيقونة الفئة في مربع 42 radius 14 خلفية `#E8F6F9`، العنوان 13.5/600، السطر الثاني caption (الرقم · المكان · الوقت)، وعلى الطرف badge الحالة. في السجل: شريط لون جانبي 4px بلون الحالة.

**PrimaryButton:** ارتفاع 52، radius 16، gradient (135°) تركواز → أزرق، ظل `primaryButton`. الحالات: pressed (scale 0.97)، disabled (رمادي بدون ظل)، loading (شريط تقدم داخلي، مش spinner).
**SecondaryButton:** أبيض، حد 1.5px `#1371B8`.
**HtiField:** ارتفاع 54، radius 16. focused: حد أزرق + حلقة 4px. error: أحمر + helper text.
**HtiChip:** ارتفاع 36، radius 18. selected: خلفية `#181D38` ونص أبيض.

## 3. الشاشات

### 3.1 تسجيل الدخول `features/auth/login_screen.dart` (مرجع: screens/01_login.png)
1. OrbitHero ارتفاع 330: لوجو 76px في النص (حد تركواز)، عنوان "بلاغات المعهد" 22/700، سطر فرعي "المعهد العالي التكنولوجي · العاشر من رمضان".
2. كارت أبيض عايم (top: 262، هوامش 20، radius 20، ظل `login`):
   - Segmented tabs: **طالب** | **أمن الجامعة** (الاختيار خلفية `#181D38` ونص أبيض، radius 11). تغيير التاب بيغيّر label حقل الهوية: طالب = "الرقم الجامعي"، أمن = "كود الموظف".
   - حقل الهوية (أيقونة idcard)، حقل كلمة المرور (lock + eye toggle).
   - "نسيت كلمة المرور؟" رابط أزرق 12px.
   - زر "تسجيل الدخول" Primary، وتحته "الدخول بالبصمة" Secondary (أيقونة finger) بيظهر لو الجهاز بيدعم `local_auth`.
3. أسفل الشاشة: "لسه مفيش حساب؟ سجّل بالرقم الجامعي" (للطالب بس).
السلوك: validation inline عند فقدان التركيز. عند الخطأ: اهتزاز أفقي للكارت (انظر الحركة)، وحد أحمر على الحقل.

### 3.2 الرئيسية `features/home/home_screen.dart` (مرجع: screens/02_home.png)
1. OrbitHero 262: صف فيه أفاتار حرف الاسم (دايرة تركواز 44) يمين، وعلى اليسار جرس (مربع 44 radius 14 شفاف أبيض 12%) ولوجو 44.
2. "أهلاً يا {الاسم}" 24/700 + سطر "بلّغ عن أي مشكلة في المعهد، وأمن الجامعة هيتابعها معاك".
3. كارت الإحصائيات عايم (top 206): ٣ أعمدة: إجمالي البلاغات (نص أساسي)، تم الحل (`#1371B8`)، قيد المتابعة (`#06BBCC`). الرقم 26/700 والتسمية caption. الأرقام بتعدّ لحد القيمة (count-up).
4. CTA "تقديم بلاغ جديد": ارتفاع 78، radius 24، gradient، أيقونة mic في مربع شفاف 46، عنوان 18 وسطر "بالصوت أو الصور مع تحديد موقعك". الضغط بيفتح 3.3.
5. شبكة ٣ اختصارات: بلاغ صوتي (يفتح 3.3 وبيبدأ تسجيل)، تتبع الحالة (3.6)، مساعد اللائحة (3.5).
6. "آخر النشاط": آخر ٢ إشعار كـ ReportCard مصغّر.
7. Bottom nav.
البيانات: `GET /reports/summary` و `GET /reports?limit=2`. اعرض Skeleton (قسم الحركة) لحد ما توصل.

### 3.3 تقديم بلاغ `features/report_new/` (مرجع: screens/03_new_report.png)
AppBar: زر رجوع + "بلاغ جديد". فورم في شاشة واحدة (من غير steps) بالترتيب:
1. حقل "عنوان البلاغ" (focused افتراضيًا).
2. Chips الفئة (اختيار واحد): أعطال (wrench)، أمن (shield)، نظافة (broom)، مخالفة (alert)، أخرى.
3. حقل الوصف متعدد السطور (ارتفاع 104).
4. كارت التسجيل الصوتي: زر mic تركواز، العداد، وموجة صوت حية (13 عمود 3px ببتتحرك بحسب amplitude). ضغطة تبدأ وضغطة توقف. الصوت بيترفع كـ m4a ويتحول لنص (transcription) في الباك إند ويتحط تحت الوصف تلقائيًا.
5. صور: صف مربعات 76px radius 16. آخر مربع "أضف صورة" بحد متقطع (camera). الحد الأقصى ٥ صور، بتتضغط قبل الرفع.
6. كارت الموقع: خريطة مصغّرة 92px بدبوس ودايرة نبض، وتحتها "مبنى B، معمل ٣ ±٥م" + switch "استخدم موقعي الحالي". لو الـ switch مقفول بيظهر picker يدوي لاسم المبنى/القاعة.
7. زر "إرسال البلاغ" ثابت تحت (bottom 24).
السلوك: **Optimistic submit**: عند الضغط الشاشة بترجع فورًا للرئيسية، والبلاغ بيظهر أول القائمة بحالة "جاري الإرسال" (badge رمادي)، ولو فشل بيظهر snackbar فيه "إعادة المحاولة" والبلاغ بيفضل محفوظ محليًا (offline queue). الـ validation: العنوان والفئة والموقع مطلوبين.

### 3.4 تفاصيل وتتبع البلاغ `features/report_detail/` (مرجع: screens/04_report_detail.png)
1. AppBar "بلاغ #٢٤٨١".
2. كارت: العنوان + badge الحالة، chips (الفئة، المكان)، الوصف، شريط ميديا (صور + فيديو/صوت بأيقونة play).
3. "حالة البلاغ": Timeline رأسي. كل خطوة: دايرة 26px + خط رأسي 2px. المكتمل تركواز مع check أبيض. الحالي أزرق بحلقة نابضة (`rgba(19,113,184,.18)` ٦px). القادم رمادي `#D5DAE6`. تحت كل خطوة الوقت والملاحظة.
4. زر ثانوي "إضافة تعليق" (يفتح bottom sheet).
البيانات: realtime عبر WebSocket/SSE على `/reports/{id}/events`. تحديث الحالة بيحرّك الـ timeline (انظر الحركة) من غير reload.

### 3.5 مساعد اللائحة `features/assistant/` (مرجع: screens/05_assistant.png)
RAG على لائحة المعهد وقواعده (مش القانون).
1. OrbitHero 124 بأيقونة book واسم "مساعد اللائحة" وسطر "بيجاوب من لائحة المعهد وقواعده".
2. فقاعة المستخدم: خلفية `#181D38` نص أبيض، radius 18 (الزاوية العليا اليمنى 4). حد أقصى ٧٨٪ عرض.
3. فقاعة المساعد: أبيض بحد، radius 18 (الزاوية السفلى اليسرى 4)، أيقونة sparkle + "المساعد"، النص، وتحته chip المصدر (مثلًا "اللائحة الداخلية · المادة ١٢") وأيقونة نسخ. الضغط على chip المصدر يفتح bottom sheet بنص المادة.
4. "أسئلة مقترحة" chips (تختفي بعد أول رسالة).
5. حقل الإدخال pill (ارتفاع 50) + زر إرسال دايري بـ gradient، فوق الـ nav.
السلوك: الرد بيوصل **streaming** كلمة بكلمة. لو مفيش مصدر في اللائحة: "مش لاقي ده في اللائحة" من غير ما يألّف إجابة.

### 3.6 سجل البلاغات `features/history/` (مرجع: screens/06_history.png)
عنوان "سجل البلاغات" 20/700، حقل بحث بالرقم أو العنوان، chips فلتر (الكل، قيد التنفيذ، تم الحل، مرفوض)، قائمة ReportCard مع الشريط الجانبي. Pull-to-refresh بحركة مدارية (انظر الحركة). لو فاضي: `empty_reports.svg` + "لسه ماعملتش بلاغات".

### 3.7 كونسول أمن الجامعة: القائمة `features/security_console/list` (مرجع: screens/07_security_list.png)
1. OrbitHero 236: "أمن الجامعة" + "لوحة المتابعة" + لوجو.
2. كارت ستات عايم: جديد (أحمر `#E5484D`)، قيد التنفيذ (أزرق)، تم الحل اليوم (أخضر).
3. chips الترتيب: الأقرب (افتراضي)، الأحدث، العاجل. "الأقرب" بيرتب بالمسافة من موقع الضابط.
4. صفوف: نقطة أولوية 10px (عاجل أحمر، متوسط برتقالي، عادي تركواز)، أيقونة الفئة، العنوان، "منذ ٥ د · المكان"، badge الحالة.
Bottom nav للأمن: البلاغات، الخريطة، الملف (مفيش FAB).
السلوك: بلاغ جديد بيدخل أول القائمة بحركة slide-down مع نبض على النقطة. إشعار push للعاجل.

### 3.8 كونسول أمن الجامعة: تفاصيل البلاغ وتغيير الحالة (مرجع: screens/08_security_detail.png)
كارت البلاغ (العنوان، الوصف، ميديا)، كارت الموقع "البوابة ٢ ±٣م" + "افتح الخريطة"، صف المُبلِّغ (الاسم · الصفة، من غير بيانات تواصل)، **Segmented** لتغيير الحالة (جديد، استلمته، قيد التنفيذ، تم الحل)، حقل ملاحظة داخلية (مش بتظهر للطالب)، وأزرار "تعيين فرد" (Secondary) و"حفظ التحديث" (Primary).
السلوك: اختيار الحالة بيتحدث فورًا (optimistic) والـ API بيتأكد في الخلفية. لو فشل: الرجوع للحالة السابقة مع snackbar. تغيير الحالة بيبعت إشعار للطالب.

### 3.9 داشبورد الإدارة (ويب 1280×800) `features/admin_dashboard/` (مرجع: screens/09_admin_dashboard.png)
sidebar يمين (250px، gradient كحلي، أقواس مدارية في الركن): نظرة عامة، كل البلاغات، فريق الأمن، اللائحة والمساعد، الإعدادات. المحتوى: عنوان + بحث + جرس، ٤ كروت KPI (إجمالي، قيد التنفيذ، متوسط وقت الحل، نسبة الحل)، رسم أعمدة حسب الفئة (ألوان: أعطال أزرق، أمن أحمر، نظافة تركواز، مخالفات برتقالي، أخرى إنديجو)، رسم خطي يومي (خط تركواز 3px ونقاط بحد أزرق)، وجدول آخر البلاغات. استخدم `fl_chart`. تحت 900px عرض: الـ sidebar يتحول لـ drawer.

## 4. الحركة والـ Animations (تنفيذي)

**المبدأ:** مفيش spinner ولا CircularProgressIndicator في أي مكان في التطبيق. الإحساس إن كل حاجة جاهزة: الشاشات بتظهر فورًا بالهيكل (skeleton)، والإجراءات بتتنفذ بصريًا قبل رد السيرفر (optimistic). أي انتظار لازم يتعبر عنه بحركة هادية (shimmer أو شريط تقدم) مش بدوّامة.

### 4.1 التوكنز
```dart
class Motion {
  static const instant = Duration(milliseconds: 90);
  static const fast    = Duration(milliseconds: 160);
  static const base    = Duration(milliseconds: 240);
  static const slow    = Duration(milliseconds: 380);
  static const hero    = Duration(milliseconds: 600);
  static const orbit   = Duration(seconds: 24);
  static const standard   = Cubic(0.2, 0.0, 0.0, 1.0);
  static const emphasized = Cubic(0.05, 0.7, 0.1, 1.0);
  static const exit       = Cubic(0.3, 0.0, 0.8, 0.15);
  static const stagger = Duration(milliseconds: 40);
}
```
احترم `MediaQuery.disableAnimations` (Reduce Motion): الحركات الزخرفية (orbit، count-up) تتقفل، والانتقالات تبقى fade 90ms.

### 4.2 انتقالات الشاشات (`CustomTransitionPage`)
- **دخول شاشة تفصيلية (push):** slide أفقي من اليسار لليمين (الاتجاه الطبيعي في RTL) بإزاحة 24px + fade، `base` (240ms)، منحنى `emphasized`. الشاشة اللي ورا بتتحرك 8px وتخفت لـ 0.94.
- **الرجوع:** عكس الدخول، `fast` (160ms)، منحنى `exit`. يدعم الـ swipe-back التفاعلي.
- **التنقل بين تابات الـ bottom nav:** cross-fade `fast` من غير slide، مع الحفاظ على الـ state (`IndexedStack`).
- **تقديم بلاغ (من الـ FAB):** bottom sheet كامل الشاشة بيطلع من تحت (`slow`، `emphasized`) مع خلفية معتمة تدخل بـ fade. الإرسال الناجح: الشاشة بتنزل، والكارت الجديد بيظهر في الرئيسية.
- **Hero transition:** كارت البلاغ في القائمة -> الأيقونة والعنوان بيعملوا `Hero` للتفاصيل (`base`).

### 4.3 Skeleton و Optimistic UI
- كل قائمة وكارت إحصائيات يبدأ بـ **Skeleton** بنفس مقاسات المحتوى الحقيقي بالظبط (من غير layout shift): مستطيلات `#E6EAF1` radius نفس العنصر، و**shimmer** gradient عابر (`#E6EAF1` → `#F3F5FA` → `#E6EAF1`) بسرعة 1200ms linear loop، الاتجاه من اليسار لليمين.
- عند وصول البيانات: cross-fade من الـ skeleton للمحتوى `fast`، والعناصر بتدخل بـ **stagger** (40ms بين كل عنصر، أول 8 عناصر بس، كل واحد fade + slide-up 12px).
- **Cache first:** اعرض آخر بيانات محفوظة فورًا (Hive/Isar) وحدّثها في الخلفية. مفيش skeleton لو عندك cache، والتحديث بيتم بصمت.
- **Optimistic actions:** إرسال بلاغ، تغيير حالة (أمن)، إرسال رسالة للمساعد، إضافة تعليق: الواجهة بتتحدث في نفس اللحظة. الحالة المؤقتة: بادج رمادي "جاري الإرسال" بدل spinner. لو فشل: snackbar بزر "إعادة المحاولة" وكارت يهتز (انظر 4.5) ويفضل في الـ queue المحلي.
- **أزرار في حالة loading:** الزر يفضل بنفس حجمه، النص بيتبدل لـ"جاري الإرسال" وشريط تقدم رفيع 3px تحته بيتحرك (indeterminate، 900ms). ممنوع spinner داخل الزر.
- **Pull-to-refresh:** بدل الدوّامة، دايرة مدارية صغيرة (قوس 270° بـ stroke 2.5px تركواز) بتلف حوالين نقطة صفراء. بتظهر مع السحب (progress-driven) وبتختفي بـ fade `fast`.
- **الصور:** blur-up (BlurHash مصغر ثم الصورة بـ fade 200ms). ممنوع placeholder فاضي.
- **Prefetch:** عند ظهور قائمة، حمّل تفاصيل أول ٣ بلاغات. وعند hover/long-press على كارت ابدأ تحميل تفاصيله.

### 4.4 Micro-interactions (القيم تنفيذية)
| العنصر | الحركة | المدة / المنحنى |
|---|---|---|
| أي زر / كارت قابل للضغط (`Pressable`) | scale 1 → 0.97 عند الضغط، يرجع 1 عند الرفع. مع `HapticFeedback.selectionClick()` | `instant` / standard |
| Chip filter | تبديل الخلفية بـ `AnimatedContainer`، وscale 1.04 → 1 | `fast` |
| Bottom nav tab | الأيقونة تعمل scale 0.85 → 1.1 → 1 (bounce) واللون يتبدل | `base` |
| FAB (إبلاغ) | عند الضغط: scale 0.92، وبعدها يتحول لـ bottom sheet بـ `Hero` | `base` |
| Switch الموقع | الكرة تتحرك بـ spring (stiffness 500, damping 30) واللون يتبدل | ~`base` |
| Segmented control (الدور / الحالة) | المؤشر المختار (pill) بينزلق بين العناصر (`AnimatedAlign`) بدل ما يتبدل | `base` / emphasized |
| حقل focused | الحد يتحول للأزرق والحلقة 4px تظهر بـ fade | `fast` |
| حقل error | اهتزاز أفقي: ±6px × 3 مرات + الحد أحمر + `HapticFeedback.mediumImpact` | 300ms |
| موجة التسجيل الصوتي | كل عمود بيتغير ارتفاعه حسب amplitude (تحديث 50ms) بـ `AnimatedContainer` | 80ms |
| إضافة صورة | المربع الجديد يدخل scale 0.6 → 1 + fade، والمربعات الباقية تنزلق لمكانها | `base` / emphasized |
| حذف صورة | scale → 0.6 + fade out، والباقي ينزلق | `fast` |
| الأرقام في الإحصائيات | count-up من 0 للقيمة | `hero` / standard، مرة واحدة عند أول ظهور |
| سويتش تغيير حالة (أمن) | الـ pill ينزلق، ولون الـ badge بيتغير بـ cross-fade، وتظهر علامة صح صغيرة | `base` |

### 4.5 حركات خاصة بالهوية
- **القمر المداري (Orbit moon):** النقطة الصفراء في OrbitHero بتتحرك على القوس الخارجي بشكل دائم وبطيء: لفة كاملة كل 24 ثانية (`Motion.orbit`)، `Curves.linear`، `Transform.rotate` حوالين مركز القوس (RepaintBoundary عشان الأداء). والقوسين نفسهم parallax خفيف مع الـ scroll (إزاحة 0.15× من سرعة السكرول). يتقفل لو Reduce Motion.
- **نبض البلاغ الحالي:** حلقة الخطوة الحالية في الـ timeline بتنبض: scale 1 → 1.35 + opacity 0.5 → 0 كل 1600ms (`easeOut`) بشكل دائم.
- **تحديث حالة realtime:** عند وصول تغيير حالة: الخطوة الجديدة تتحول للمكتمل (الدايرة تتلون وعلامة الصح ترسم نفسها بـ stroke animation 240ms)، والخط الرأسي يتملي من فوق لتحت `slow`، والدايرة التالية تبدأ تنبض.
- **بلاغ جديد في كونسول الأمن:** الصف ينزل من فوق (slide-down 24px + fade `base`)، والقائمة تحتيه تنزاح بـ `AnimatedList`، ونقطة الأولوية تنبض ٣ مرات.
- **ظهور رسالة المساعد:** streaming كلمة بكلمة (كل كلمة fade-in 120ms)، وقبل أول كلمة تظهر ٣ نقط مدارية صغيرة (٣ دوائر ٦px تركواز بتتحرك على قوس، مش دوّامة) لمدة لا تزيد عن أول بايت. الـ chip بتاع المصدر يدخل slide-up بعد انتهاء النص.
- **إرسال بلاغ ناجح:** الكارت الجديد يظهر في الرئيسية بـ scale 0.96 → 1، والرقم في الإحصائيات يزيد بـ count-up قصير (240ms)، وتومض حواف الكارت بتركواز مرة واحدة.
- **تسجيل الدخول:** عند النجاح، الكارت العايم يرتفع ويخفت (`base`) والهيرو يتقلص من 330 لـ 262 (`hero`، emphasized) ويتحول لشاشة الرئيسية بدون قطع بصري (shared element للهيرو واللوجو).

### 4.6 أداء
- 60fps كحد أدنى. استخدم `RepaintBoundary` حول الـ OrbitHero وحول الـ skeletons.
- `AnimatedBuilder` بدل `setState` للحركات المستمرة. ممنوع `Opacity` على قوائم كبيرة (استخدم `FadeTransition`).
- ممنوع أي حركة تأخر ظهور المحتوى: الحد الأقصى لأي انتقال 380ms (ما عدا الـ orbit والـ pulse الزخرفيين).

## 5. الأصول (Assets)
```
assets/hti_logo.jpeg
assets/icons/ic_*.svg  (33 أيقونة، stroke 1.8، 24x24)
assets/illustrations/orbit_hero.svg
assets/illustrations/empty_reports.svg
assets/illustrations/empty_chat.svg
design_tokens.json
screens/*.png  (مراجع بصرية 2x)
```
الأيقونات المتاحة: mic, pin, clock, book, home, list, user, bell, shield, plus, back, check, lock, idcard, eye, finger, camera, image, send, search, filter, alert, wrench, broom, sparkle, chart, users, logout, globe, play, copy, target, x.

## 6. الـ API المتوقع (للربط)
FastAPI (من المشروع الحالي): `POST /auth/login` (role)، `GET /reports/summary`، `GET/POST /reports`، `GET /reports/{id}`، `PATCH /reports/{id}/status` (أمن)، `POST /reports/{id}/comments`، `POST /media`، `POST /assistant/chat` (SSE streaming)، `GET /admin/stats`. أسماء الحقول تتأكد من الـ backend الحالي، والتصميم مش بيعتمد عليها.

## 7. اختبار القبول
1. كل الشاشات RTL بدون نص مقلوب أو خارج الإطار على 360×640 و 390×844 و 430×932.
2. مفيش `CircularProgressIndicator` في الكود (`grep` لازم يرجّع صفر).
3. كل زر pressed بيعمل scale 0.97، ومفيش layout shift عند تبديل skeleton بالمحتوى.
4. Reduce Motion شغّال: مفيش orbit ولا count-up.
5. مطابقة بصرية مع `screens/*.png` بفرق أقل من 4px في المسافات الرئيسية.
