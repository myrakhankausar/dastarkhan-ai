# 🍽️ Дастархан AI — Қазақстанның Бірінші AI Тамақ Жоспарлаушысы

> "Суретке түсір, AI анықтайды, рецепт дайын!"

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Auth+Firestore-orange?logo=firebase)
![Claude AI](https://img.shields.io/badge/Claude-Vision+AI-purple)
![License](https://img.shields.io/badge/License-MIT-green)

---

## 📱 Қосымша туралы

Дастархан AI — суретке түсірілген өнімдерден автоматты рецепт жасайтын Flutter мобильді қосымшасы. Claude Vision API арқылы тоңазытқыштағы өнімдерді анықтап, қазақша немесе орысша рецепт ұсынады.

### Негізгі мүмкіндіктер
- 📸 **AI өнім тану** — Фотодан 20+ өнімді Claude Vision арқылы анықтайды
- 🍳 **Рецепт генерация** — Қазақша/орысша, ұлттық тағамдар базасы
- 🛒 **Жетіспеген тізім** — Авто-тізім, дүкенге баруды жеңілдетеді
- ❤️ **Таңдаулылар** — Рецептерді сақтау, рейтинг, тарих
- 🔐 **Firebase Auth** — Email/Password + Google Sign In
- 💎 **Freemium** — Тегін: 5 рецепт/күн, Premium: $2.99/ай шексіз

---

## 🚀 Орнату нұсқаулығы

### 1. Flutter орнату
```bash
# Flutter SDK орнату (егер жоқ болса)
# https://flutter.dev/docs/get-started/install
flutter doctor
```

### 2. Жобаны клондау
```bash
git clone https://github.com/YOUR_USERNAME/dastarkhan_ai.git
cd dastarkhan_ai
flutter pub get
```

### 3. Firebase баптау

#### 3.1 Firebase жобасын жасау
1. [Firebase Console](https://console.firebase.google.com) ашыңыз
2. "Add project" → "dastarkhan-ai" деп атаңыз
3. Android қосымша қосыңыз:
   - Package name: `kz.dastarkhan.ai`
   - App nickname: `Дастархан AI`

#### 3.2 google-services.json
```
android/app/google-services.json файлын жүктеп,
жобадағы placeholder файлды ауыстырыңыз
```

#### 3.3 Firebase сервистерін қосу
Firebase Console-да:
- **Authentication** → Enable:
  - ✅ Email/Password
  - ✅ Google
- **Firestore Database** → Create database (production mode)
- **Storage** → Enable (суреттер үшін)

#### 3.4 Firestore ережелері
Firebase Console → Firestore → Rules → Paste:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      match /recipes/{recipeId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

#### 3.5 firebase_options.dart жаңарту
```dart
// lib/firebase_options.dart файлын өз мәліметтеріңізбен толтырыңыз
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_API_KEY',
  appId: 'YOUR_ACTUAL_APP_ID',
  ...
);
```

### 4. Claude API кілтін қосу

```dart
// lib/services/claude_service.dart файлында:
static const String _apiKey = 'YOUR_CLAUDE_API_KEY_HERE';
```

Claude API кілтін алу: [console.anthropic.com](https://console.anthropic.com)

### 5. Іске қосу
```bash
# Android эмулятор немесе нақты құрылғы
flutter run

# APK жасау
flutter build apk --release
```

---

## 📁 Жоба құрылымы

```
dastarkhan_ai/
├── lib/
│   ├── main.dart                    # Басты файл
│   ├── firebase_options.dart        # Firebase конфигурация
│   ├── models/
│   │   ├── user_model.dart          # Пайдаланушы моделі
│   │   └── recipe_model.dart        # Рецепт моделі
│   ├── services/
│   │   ├── auth_service.dart        # Firebase Auth
│   │   ├── claude_service.dart      # Claude AI API
│   │   └── recipe_service.dart      # Firestore CRUD
│   ├── screens/
│   │   ├── splash_screen.dart       # Жүктелу экраны
│   │   ├── home_screen.dart         # Негізгі экран
│   │   ├── recipe_detail_screen.dart# Рецепт бетшесі
│   │   ├── auth/
│   │   │   ├── login_screen.dart    # Кіру
│   │   │   └── register_screen.dart # Тіркелу
│   │   └── tabs/
│   │       ├── scan_tab.dart        # AI Сканер
│   │       ├── recipes_tab.dart     # Рецепттер
│   │       ├── shopping_tab.dart    # Дүкен тізімі
│   │       ├── favorites_tab.dart   # Таңдаулылар
│   │       └── profile_tab.dart     # Профиль
│   ├── widgets/
│   │   └── recipe_card.dart        # Рецепт картасы
│   └── utils/
│       └── app_theme.dart          # Дизайн тақырыбы
├── android/
│   └── app/
│       ├── google-services.json    # ⚠️ Өзіңіздікін қойыңыз
│       └── build.gradle
├── pubspec.yaml
├── firestore.rules
└── README.md
```

---

## 🎨 Баллдар бойынша критерийлер

| Критерий | Статус |
|----------|--------|
| ✅ Sign In with Google (Firebase Auth) | Іске асырылды |
| ✅ Sign In with Email & Password | Іске асырылды |
| ✅ Email тіркелгенде автоматты жіберіледі | Іске асырылды |
| ✅ Sign Out & session persistence | Іске асырылды |
| ✅ Firebase Firestore негізгі дерекқор | Іске асырылды |
| ✅ Негізгі мүмкіндік end-to-end жұмыс істейді | Іске асырылды |
| ✅ Пайдаланушы ағыны pitch-пен сәйкес | Іске асырылды |
| ✅ Мәселе шешілген (AI рецепт) | Іске асырылды |
| ✅ Мақсатты пайдаланушы дербес пайдалана алады | Іске асырылды |
| ✅ Қолданба crash жоқ | Іске асырылды |
| ✅ Custom icon (баптаңыз) | Баптаңыз |
| ✅ Тұрақты түс тақырыбы (қою жасыл) | Іске асырылды |
| ✅ Responsive дизайн | Іске асырылды |
| ✅ CRUD (Create, Read, Update, Delete) | Іске асырылды |
| ✅ APK жасауға дайын | Іске асырылды |
| ✅ GitHub README | Осы файл |

---

## 💰 Бизнес модель

| | Тегін | Premium |
|---|---|---|
| Рецепт/күн | 5 | Шексіз |
| AI өнім тану | ✅ | ✅ |
| Дүкен тізімі | ✅ | ✅ |
| Таңдаулылар | ✅ | ✅ |
| Баға | Тегін | $2.99/ай |

**Серіктестік:** Magnum / Small дүкен реферал комиссия

---

## 🛠️ Қолданылған технологиялар

- **Flutter** 3.0+ — мобильді фреймворк
- **Firebase Auth** — аутентификация
- **Cloud Firestore** — дерекқор
- **Claude API** (claude-opus-4-5) — AI
- **image_picker** — камера/галерея
- **google_sign_in** — Google кіру

---

## 📞 Байланыс

**Дастархан AI** — Made with ❤️ in Kazakhstan 🇰🇿
