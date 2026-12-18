# تطبيق لقط ⚡ - المخزن الموحد (Laqt - Unified Vault)

تطبيق أندرويد ذكي محلي بالكامل (**Offline-First**) يحول جوالك إلى صندوق حفظ موحد للروابط، النصوص، الصور، والتسجيلات الصوتية، مع تلخيص واستخراج الوسوم بالذكاء الاصطناعي.

## 🌟 الميزات الرئيسية
- **التخزين المحلي الأول (Offline-First):** بياناتك ومحفوظاتك تبقى مخزنة بأمان على جوالك باستخدام قاعدة بيانات Drift (SQLite) المحلية دون الحاجة لإنترنت أو تسجيل دخول إجباري.
- **التلخيص والبحث بالذكاء الاصطناعي:** استخراج النقاط الرئيسية والملخصات الذكية وتوليد الوسوم التلقائية.
- **الاستقبال السريع عبر الشير (Share Intent):** حفظ مباشر من أي تطبيق آخر (واتساب، يوتيوب، المتصفح) بضغطة زر.
- **التلخيص والوسوم بـ Google Gemini:** تحليل للمحتوى عند طلب المستخدم، بمفتاح API يُدخل من إعدادات التطبيق أو يُمرر اختيارياً وقت البناء.
- **واجهة عربية عصرية (RTL):** مصممة بالكامل وفق معايير Material 3 وخط Tajawal العربي.

## 📱 التقنيات المستخدمة
- **Flutter & Material 3** (Arabic RTL Architecture)
- **Drift / SQLite** (Local Offline-First Database)
- **Flutter Riverpod** (State Management)
- **Receive Sharing Intent** (Android System Integration)
- **Google Gemini API** (Direct client request; app-entered or optional build-time key)
- **GitHub Actions** (CI/CD Automated Cloud Build Pipeline)

## إعداد Gemini API

يمكن إدخال مفتاح Google AI Studio وحفظه بأمان على الجهاز من إعدادات التطبيق،
أو تمريره اختيارياً وقت البناء. يُرسل إلى Gemini عبر HTTPS عند طلب التحليل فقط.
تذكّر أن المفتاح الذي يستهلكه تطبيق هاتف مباشرة يصبح قابلاً للاستخراج من APK؛
لا يمكن اعتباره سراً كاملاً. راجع
[ملاحظات الأمان وإعداد Gemini](docs/gemini-setup.md).
