# Шпаргалка к защите

## Демо за 3 минуты

1. **Запуск** — splash с логотипом, сразу нужная тема (загружена до `runApp`).
2. **Главная** — спиннер → лента курсов (REST). Потянуть вниз — Pull-to-Refresh.
3. **Поиск** — набрать «джаз»: фильтр срабатывает через 400 мс после ввода (debounce). Чипы категорий.
4. **Курс** — тап по карточке: Hero-анимация обложки, листать фото (PageView).
5. **«Записаться»** — бейдж «Запись» внизу и в шапке обновился сразу (общий `CartProvider`).
6. **Моя запись** — +/- месяцев, итог, «Отправить заявку» → форма имени/телефона (шифруется).
7. **Тёмная тема** → **убить приложение** → открыть: тема, запись, избранное на месте.
8. **Deep link**: `adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3"` / `xcrun simctl openurl booted "narxoz://store/product/3"`.
9. **Авиарежим** → «Повторить» на экране ошибки.

## Вероятные вопросы

**Где хранится глобальное состояние?**
`lib/providers/`. Все провайдеры наследуют `ChangeNotifier` и регистрируются в `MultiProvider` в `lib/main.dart`. Изменение → `notifyListeners()` → перестраиваются виджеты, которые сделали `watch`.

**Почему `context.watch` в build, а `context.read` в onPressed?**
`watch` подписывает виджет на изменения — нужен там, где рисуем данные (`MainShell` бейдж, `CartScreen`). `read` берёт провайдер один раз без подписки — для действий (`context.read<CartProvider>().add(product)` в `product_detail_screen.dart`). `watch` в обработчике нажатия вызвал бы ошибку/лишние перестройки.

**Как экран B обновляет бейдж на экране A?**
Экран курса вызывает `CartProvider.add()` → `notifyListeners()`. `MainShell.build` делает `context.watch<CartProvider>().count` → `Badge` перерисовывается.

**Как устроен fromJson?**
`lib/models/product.dart`: `price: (json['price'] as num).toDouble()` — в JSON цена может быть `45000` (int) или `45000.0` (double); прямой `as double` упал бы на int. Необязательные поля — через `as String? ?? 'значение по умолчанию'`.

**Какие состояния у сети?**
`enum LoadStatus { initial, loading, success, error }` в `product_provider.dart`. `HomeScreen._buildBody` делает `switch`: спиннер / лента / `ErrorView` с кнопкой «Повторить» → `fetchProducts()`.

**Что будет без интернета?**
`ApiService` ловит `TimeoutException`, `FormatException` и ошибки соединения, пробует резервный CDN, потом бросает `ApiException` с понятным текстом → состояние `error`. Избранное и запись при этом доступны — они на диске.

**Почему тема не мигает при запуске?**
В `main()` до `runApp()`: `await SharedPreferences.getInstance()` → `ThemeProvider` читает тему синхронно, `MaterialApp` получает правильный `themeMode` в первом кадре.

**Как сохраняется корзина?**
`StorageService.saveCart` → `jsonEncode(items.map((e) => e.toJson()).toList())` в SharedPreferences. При старте `CartProvider` читает `readCart()` → `jsonDecode` → `CartItem.fromJson`. Тест «Kill App & Restart» — `test/widget_test.dart`.

**Зачем flutter_secure_storage, если есть SharedPreferences?**
SharedPreferences — обычный файл (XML/plist). Имя и телефон — персональные данные, поэтому они шифруются: iOS Keychain, Android Keystore (`encryptedSharedPreferences: true`).

**Как работает deep link?**
Схема `narxoz` и хост `store` прописаны в `AndroidManifest.xml` (intent-filter) и `Info.plist` (`CFBundleURLTypes`). Система передаёт во Flutter путь `/product/3`, GoRouter сопоставляет маршрут `/product/:id`. Если приложение открыто по ссылке и истории нет, кнопка «Назад» ведёт на главную (`AdaptiveBackButton`).

**Как сделан debounce?**
`ProductProvider.onSearchChanged`: на каждый символ отменяем старый `Timer` и запускаем новый на 400 мс; фильтр применяется только когда пользователь перестал печатать.

**Как избегаете overflow?**
Текст — `maxLines` + `TextOverflow.ellipsis`; строки — `Expanded`/`Flexible`; чипы — `Wrap` и горизонтальный `ListView`; длинные экраны — `SingleChildScrollView`; на планшете контент ограничен `ConstrainedBox(maxWidth: 760)`.

**Почему Hero-теги разные (`home-3`, `fav-3`)?**
Ветки нижней навигации живут одновременно (`StatefulShellRoute.indexedStack`); одинаковый тег в двух местах дал бы конфликт Hero. Тег передаётся в экран курса через `extra`.
