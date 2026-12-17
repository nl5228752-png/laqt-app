# تطبيق لقط ⚡ - المخزن الموحد (Laqt - Unified Vault)

تطبيق أندرويد ذكي محلي بالكامل (**Offline-First**) يحول جوالك إلى صندوق حفظ موحد للروابط، النصوص، الصور، والتسجيلات الصوتية، مع تلخيص واستخراج الوسوم بالذكاء الاصطناعي ونظام نسخ احتياطي اختياري عبر **Google Drive**.

## 🌟 الميزات الرئيسية
- **التخزين المحلي الأول (Offline-First):** بياناتك ومحفوظاتك تبقى مخزنة بأمان على جوالك باستخدام قاعدة بيانات Drift (SQLite) المحلية دون الحاجة لإنترنت أو تسجيل دخول إجباري.
- **التلخيص والبحث بالذكاء الاصطناعي:** استخراج النقاط الرئيسية والملخصات الذكية وتوليد الوسوم التلقائية.
- **الاستقبال السريع عبر الشير (Share Intent):** حفظ مباشر من أي تطبيق آخر (واتساب، يوتيوب، المتصفح) بضغطة زر.
- **النسخ الاحتياطي الاختياري على Google Drive:** إمكانية ربط حساب جوجل اختياريًا لحفظ واستعادة بياناتك السحابية عند تغيير الجوال.
- **التلخيص والوسوم بـ Google Gemini:** تحليل للمحتوى عند طلب المستخدم، بمفتاح يمرّر وقت بناء التطبيق من ملف إعداد محلي خارج المستودع.
- **واجهة عربية عصرية (RTL):** مصممة بالكامل وفق معايير Material 3 وخط Tajawal العربي.

## 📱 التقنيات المستخدمة
- **Flutter & Material 3** (Arabic RTL Architecture)
- **Drift / SQLite** (Local Offline-First Database)
- **Flutter Riverpod** (State Management)
- **Receive Sharing Intent** (Android System Integration)
- **Google Gemini API** (Direct client request; build-time local configuration)
- **Google Drive AppData API** (Optional Cloud Backup)
- **GitHub Actions** (CI/CD Automated Cloud Build Pipeline)

## إعداد النسخ الاحتياطي على Google Drive

يستخدم التطبيق Google Sign-In وصلاحية `drive.appdata` فقط، ويرفع نسخة SQLite
مشفّرة عند طلب المستخدم يدوياً. يحتاج المطوّر إلى تهيئة Google Drive API وشهادة
OAuth Android قبل اختبار تسجيل الدخول؛ راجع [دليل إعداد Google Cloud وOAuth](docs/google-drive-setup.md).
عبارة الاستعادة لا تُخزّن، وهي مطلوبة لفك النسخة على جهاز آخر.

## إعداد Gemini API

مرّر مفتاح Google AI Studio عند بناء التطبيق من ملف إعداد محلي خارج المستودع؛
لا تضفه إلى ملفات Dart أو Gradle أو GitHub. يُرسل إلى Gemini عبر HTTPS عند
طلب التحليل فقط. تذكّر أن المفتاح الذي يستهلكه تطبيق هاتف مباشرة يصبح قابلاً
للاستخراج من APK؛ لا يمكن اعتباره سراً كاملاً. راجع
[ملاحظات الأمان وإعداد Gemini](docs/gemini-setup.md).
