# شاشة تسجيل الدخول — S FASHION

المتطلبات: Flutter 3.16 أو أحدث (Dart 3). لا توجد أي حزم خارجية.

## 1. انسخ الملفات

انسخ محتويات هذا المجلد فوق مجلد مشروعك (خذ نسخة احتياطية من `login_screen.dart` الحالي أولاً):

```
lib/
  login_preview.dart                 معاينة بدون سيرفر (اختياري)
  screens/
    login_screen.dart                يستبدل ملفك الحالي
  widgets/login/
    luxe_login_view.dart             تجميع الواجهة كاملة
    luxe_theme.dart                  الألوان والنصوص والمقاسات
    luxe_motion.dart                 توقيت الأنيميشن والضغط والانتقال
    luxe_painters.dart               الإطارات الذهبية والأيقونات والخط
    luxe_background.dart             الخلفية الثابتة
    login_header.dart                الشعار و Welcome Back
    luxe_text_field.dart             حقل الإدخال وزر العين
    login_options_row.dart           Remember Me و Forgot Password
    luxe_login_button.dart           زر Login
    social_login_section.dart        or و Google و Apple
    sign_up_row.dart                 Sign Up
    welcome_script_data.dart         منحنيات Welcome Back (لا تعدله)
images/login/
    login_bg.jpg  logo_emblem.png  logo_wordmark.png
    logo_ornament.png  google.png  apple.png
fonts/
    Figtree-Regular.ttf  Figtree-Medium.ttf  Figtree-SemiBold.ttf
test/
    luxe_login_view_test.dart        اختبارات Overflow والتفاعل
```

## 2. أضف إلى pubspec.yaml

ادمج هذه الأسطر مع قسم `flutter:` الموجود لديك، ولا تكرر القسم:

```yaml
flutter:
  uses-material-design: true
  assets:
    - images/login/
  fonts:
    - family: Figtree
      fonts:
        - asset: fonts/Figtree-Regular.ttf
          weight: 400
        - asset: fonts/Figtree-Medium.ttf
          weight: 500
        - asset: fonts/Figtree-SemiBold.ttf
          weight: 600
```

## 3. شغّل

```
flutter pub get
flutter analyze lib/screens/login_screen.dart lib/widgets/login
flutter test test/luxe_login_view_test.dart
flutter run -t lib/login_preview.dart
flutter run
```

## 4. ما يحتاج ربطاً منك (معلّم بـ TODO في login_screen.dart)

- **Google و Apple:** الأزرار جاهزة، لكنها تعرض رسالة "coming soon" حتى تربطها بـ `AuthService`.
- **Remember Me:** الاختيار يعمل بصرياً، لكن حفظ الجلسة يحتاج التخزين المستخدم في مشروعك.

## تعديلات سريعة

- إخفاء رابط الضيف: `LoginScreen(showGuestOption: false)`
- سرعة الدخول وترتيبه: `LuxeTimeline` في `luxe_motion.dart`
- الألوان: `LuxeColors` في `luxe_theme.dart`

خط Figtree مرخّص بـ SIL Open Font License (النص في `fonts/Figtree-OFL.txt`).
