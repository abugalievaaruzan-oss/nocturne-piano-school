# Nocturne — школа игры на фортепиано 🎹

Мобильное приложение офлайн-школы фортепиано (Flutter, iOS + Android).
Стиль — чёрно-белый, как клавиши рояля, с бордовым акцентом.
**Онлайн-уроков нет:** приложение помогает выбрать курс и записаться на очные занятия.

> Final Project · Flutter · Provider · GoRouter · REST API · Offline persistence

## Скриншоты

| Курсы | Курс | Моя запись |
|---|---|---|
| <img src="docs/screenshots/01_home.png" width="240"> | <img src="docs/screenshots/02_detail.png" width="240"> | <img src="docs/screenshots/03_cart.png" width="240"> |

| Профиль | Тёмная тема | Нет интернета + Retry |
|---|---|---|
| <img src="docs/screenshots/04_profile.png" width="240"> | <img src="docs/screenshots/05_dark.png" width="240"> | <img src="docs/screenshots/06_error.png" width="240"> |

## Возможности

| Экран | Что умеет |
|---|---|
| **Курсы** (главная) | Лента курсов из REST API, поиск с debounce, фильтр по категориям, Pull-to-Refresh, переключатель темы |
| **Курс** (детали) | Hero-анимация обложки, карусель фото на `PageView`, кнопка «Записаться», избранное, копирование deep link |
| **Избранное** | Сохранённые курсы (работают без интернета) |
| **Моя запись** | Корзина курсов: количество месяцев, итог, отправка заявки |
| **Профиль** | Имя и телефон в зашифрованном хранилище, тёмная тема, информация о школе |

## Соответствие критериям

| Критерий | Где в коде |
|---|---|
| Папки `models/ providers/ screens/ widgets/` | `lib/` (+ `services/`, `router/`, `theme/`, `utils/`) |
| Null safety, `const` конструкторы, линтер | `analysis_options.yaml` (`prefer_const_constructors` и др.) |
| 3+ экранов, GoRouter | `lib/router/app_router.dart` — `StatefulShellRoute` + `/product/:id` |
| Без RenderFlex overflow | `Expanded`/`Flexible`, `maxLines + ellipsis`, `Wrap`, скролл, `ConstrainedBox(maxWidth: 760)` для планшетов; проверено в `test/layout_test.dart` |
| Hero + PageView + Pull-to-Refresh | `widgets/product_card.dart`, `widgets/photo_carousel.dart`, `screens/home_screen.dart` |
| Provider (ChangeNotifier) | `lib/providers/*`, регистрация в `lib/main.dart` (`MultiProvider`) |
| Синхронизация экранов | «Записаться» на экране курса → бейдж «Запись» в нижней навигации (`screens/main_shell.dart`) |
| `context.watch` в build / `context.read` в onPressed | все экраны и `widgets/product_card.dart` |
| HTTP к облачному REST API | `services/api_service.dart` (`http`, таймаут, резервный CDN) |
| `Product.fromJson` с `(json['price'] as num).toDouble()` | `models/product.dart` |
| Loading → Success → Error + Retry | `providers/product_provider.dart` (`LoadStatus`), `widgets/state_views.dart` |
| Тема загружается до `runApp()` | `main.dart` → `SharedPreferences.getInstance()` → `ThemeProvider` |
| Корзина и избранное на диске (`jsonEncode`) | `services/storage_service.dart` |
| Kill App & Restart | запись, избранное, тема и профиль восстанавливаются (+ unit-тест в `test/widget_test.dart`) |
| ⭐ `flutter_secure_storage` | `services/secure_storage_service.dart` (Keychain / Keystore) |
| ⭐ Deep link `narxoz://store/product/<id>` | `router/app_router.dart` + `tool/patch_platforms.py` (AndroidManifest / Info.plist) |
| ⭐ Поиск с debounce | `ProductProvider.onSearchChanged` (400 мс) |
| ⭐ Иконка и splash | `assets/icon`, `assets/splash`, конфиги в `pubspec.yaml` |

## REST API

Данные курсов лежат в этом репозитории (`api/products.json`, фото — `api/images/`) и отдаются по HTTPS облачными CDN:

```
GET https://raw.githubusercontent.com/abugalievaaruzan-oss/nocturne-piano-school/main/api/products.json
GET https://cdn.jsdelivr.net/gh/abugalievaaruzan-oss/nocturne-piano-school@main/api/products.json   (резерв)
```

## Запуск

Нужен Flutter 3.22+ (Dart 3.4+), Xcode и/или Android Studio.

```bash
git clone https://github.com/abugalievaaruzan-oss/nocturne-piano-school.git
cd nocturne-piano-school
./setup.sh        # android/ и ios/, deep links, pub get, splash, иконка (один раз)
flutter run
```

## Проверка для защиты

**Deep link**

```bash
# Android (эмулятор или телефон)
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3"
# iOS Simulator
xcrun simctl openurl booted "narxoz://store/product/3"
```

**Kill App & Restart:** добавить курс в «Запись», включить тёмную тему, полностью закрыть приложение (свайп из списка приложений) и открыть снова — тема, запись, избранное и профиль на месте.

**Ошибка + Retry:** включить авиарежим → запустить приложение → экран ошибки → выключить авиарежим → «Повторить».

## Структура

```
lib/
├── main.dart                 # загрузка хранилищ до runApp + MultiProvider
├── app.dart                  # MaterialApp.router, светлая/тёмная тема
├── models/                   # Product, CartItem, StudentProfile
├── providers/                # Product, Cart, Favorites, Theme, Profile (ChangeNotifier)
├── services/                 # ApiService, StorageService, SecureStorageService, ApiConfig
├── router/app_router.dart    # GoRouter, нижняя навигация, deep link
├── screens/                  # Home, ProductDetail, Cart, Favorites, Profile, MainShell
├── widgets/                  # ProductCard, PhotoCarousel, SearchField, StateViews, ...
├── theme/                    # палитра и ThemeData
└── utils/formatters.dart     # 45 000 ₸, склонение «месяц»
```

## Тесты

```bash
flutter test
```

- `test/widget_test.dart` — `Product.fromJson` (int → double), форматирование цены, «Kill App & Restart» для записи и избранного.
- `test/layout_test.dart` — проход по всем экранам на маленьком телефоне (320×568), телефоне и планшете в светлой и тёмной теме: ни одного RenderFlex overflow.

GitHub Actions (`.github/workflows/flutter.yml`) на каждый push запускает `flutter analyze`, тесты и собирает release APK (вкладка **Actions → Artifacts**).

---
Автор: Abugaliyeva Aruzhan
