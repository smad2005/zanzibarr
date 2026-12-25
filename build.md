# Сборка Android APK через Docker

Сборка APK в контейнере, без локальной установки Flutter, Android SDK/NDK и Rust.

Файлы:

- `Dockerfile.android` — образ: Ubuntu 22.04, JDK 17, Android SDK (platform 35+36, build-tools 36.0.0, CMake 3.22.1, NDK 28.2.13676358), Rust с Android-таргетами, Flutter 3.44.6 (как в CI).
- `docker-compose.android.yml` — запуск сборки, кэши, вывод APK в `output/`.

## Требования

- Docker Desktop (на Windows — WSL2 backend).
- Память для Docker: не меньше 10–12 ГБ (Gradle запускается с `-Xmx8G`, см. `android/gradle.properties`).
- Место на диске: ~6 ГБ образ + ~3–4 ГБ кэши.

## Быстрый старт

```powershell
# 1. Собрать образ (один раз и после изменения Dockerfile.android)
docker compose -f docker-compose.android.yml build

# 2. Собрать APK (по умолчанию только arm64)
docker compose -f docker-compose.android.yml up
```

Результат: `output/zanzibarr-android-arm64-v8a.apk`.

`build` только готовит образ, APK собирает `up`.

## Выбор архитектур

По умолчанию собирается только `android-arm64` (современные телефоны). Rust-движок компилируется отдельно под каждую архитектуру, поэтому каждая лишняя ABI заметно удлиняет сборку.

```powershell
# Все архитектуры
$env:TARGET_PLATFORMS="android-arm,android-arm64,android-x64"
docker compose -f docker-compose.android.yml up

# Вернуть по умолчанию (только arm64)
Remove-Item Env:TARGET_PLATFORMS
```

| TARGET_PLATFORMS | Файл в `output/`                          |
|------------------|-------------------------------------------|
| `android-arm64`  | `zanzibarr-android-arm64-v8a.apk`         |
| `android-arm`    | `zanzibarr-android-armeabi-v7a.apk`       |
| `android-x64`    | `zanzibarr-android-x86_64.apk`            |

## Кэши

Исходники монтируются в контейнер с хоста (`.:/app`), поэтому образ не пересобирается при изменении кода. Все кэши и артефакты сборки лежат в именованных volume Docker с префиксом `zanzibarr_`:

| Volume                          | Путь в контейнере               | Что хранит                         |
|---------------------------------|---------------------------------|------------------------------------|
| `zanzibarr_gradle-cache`        | `/root/.gradle`                 | Gradle и Maven-зависимости         |
| `zanzibarr_app-build`           | `/app/build`                    | сборка Flutter + Rust target       |
| `zanzibarr_app-dart-tool`       | `/app/.dart_tool`               | служебные файлы Dart/Flutter       |
| `zanzibarr_app-android-gradle`  | `/app/android/.gradle`          | проектный кэш Gradle               |
| `zanzibarr_pub-cache`           | `/root/.pub-cache`              | Dart-пакеты                        |
| `zanzibarr_cargo-registry`      | `/root/.cargo/registry`         | Rust-крейты                        |
| `zanzibarr_cargo-git`           | `/root/.cargo/git`              | Rust git-зависимости               |

Почему volume, а не папки на диске Windows: через bind-mount работа с десятками тысяч мелких файлов (Gradle, `build/`, крейты) в разы медленнее.

`build/` и `.dart_tool/` вынесены в volume ещё и затем, чтобы контейнер не перезаписывал одноимённые папки хоста Linux-путями (иначе локальный `flutter run` на Windows сломается до `flutter pub get`).

Первый запуск долгий (скачивание ~2–3 ГБ зависимостей и полная компиляция Rust). Повторные — быстрее: ничего не скачивается, Rust пересобирает только изменённое.

## Тесты (гейт проверки)

Полный гейт из `AGENTS.md` §5 в том же образе: `cargo test` → `cargo clippy -D warnings` → `cargo build` (Flutter-тесты грузят `rust/target/debug/librust_lib_zanzibarr.so`) → `flutter analyze lib test` → `flutter test`.

```powershell
# После изменения Dockerfile.android — пересобрать образ
docker compose -f docker-compose.android.yml build

docker compose -f docker-compose.android.yml run --rm test           # весь гейт
docker compose -f docker-compose.android.yml run --rm test-rust      # cargo test + clippy
docker compose -f docker-compose.android.yml run --rm test-flutter   # cargo build + analyze + flutter test

docker compose -f docker-compose.android.yml run --rm codegen — FRB перегенерированы корректно из текущих Rust-исходников

docker compose -f docker-compose.android.yml run --rm test-flutter flutter test test/player_episode_switch_test.dart
```

Команду можно переопределить — например, прогнать один тест:

```powershell
docker compose -f docker-compose.android.yml run --rm test-rust cargo test bayat_idle
docker compose -f docker-compose.android.yml run --rm test-flutter flutter test test/entry_picker_test.dart
```

При переопределении `test-flutter` шаг `cargo build` пропускается: `.so` должна остаться от прошлого прогона (volume `rust-target`).

Сервис `test` в профиле `test`, поэтому обычный `up` его не запускает. `rust/target` вынесен в volume `rust-target`: хостовая папка не засоряется, и сборки между запусками кэшируются. Первый прогон долгий, потому что Rust компилируется под хост (x86_64) отдельно от Android-сборки.

## Очистка

```powershell
# Удалить контейнер и все кэши (следующая сборка начнётся с нуля)
docker compose -f docker-compose.android.yml down -v

# Удалить образ
docker rmi zanzibarr-android
```

После обновления Flutter или NDK в `Dockerfile.android`: пересобрать образ (`build`) и сделать `down -v`.

## Проблемы

- **Долго нет вывода после `Got dependencies!`** — нормально: Flutter не показывает прогресс Gradle. Смотреть, что происходит:
  ```powershell
  docker stats zanzibarr-android-1
  docker exec zanzibarr-android-1 ps -eo etime,pcpu,args --sort=-pcpu
  ```
- **Gradle падает с OutOfMemory / контейнер убит** — увеличить память Docker Desktop.
- **Предупреждение `Woah! You appear to be trying to run flutter as root`** — безвредно.
- **Обновление APK не ставится поверх установленного** — release-сборка подписана debug-ключом (`android/app/build.gradle.kts`); APK с другой машины или из CI подписан другим ключом. Удалить приложение и поставить заново.

## Альтернатива: GitHub Actions

Все платформы (Android, Windows, Linux, iOS) можно собрать в GitHub Actions: вкладка **Actions** → нужный workflow → **Run workflow** → выбрать ветку. Готовые файлы — в блоке **Artifacts** запуска. Для публичного репозитория бесплатно.

## Windows libmpv (shinchiro): версия и обновление

На Windows media_kit грузит `libmpv-2.dll` из пакета `media_kit_libs_windows_video`. Стоковый пакет media-kit застрял на снапшоте **2023-09-24** (libmpv 0.36) и не обновлялся. В репозитории лежит вендоренный форк:

- `vendor/media_kit_libs_windows_video` — копия стокового пакета 1.0.11, в которой:
  - **сам shinchiro-снапшот (.7z) закоммичен рядом с CMakeLists** — сборка ничего не скачивает, сеть не нужна;
  - CMake проверяет MD5 архива (защита от битого чекаута) и распаковывает через `cmake -E tar`;
  - ANGLE (OpenGL ES / d3dcompiler) остаётся стоковым — не трогаем;
- `pubspec.yaml` → `dependency_overrides` подключает форк по пути.

GitHub Actions и локальная сборка работают без дополнительных шагов.

### Текущая зафиксированная версия

| Поле | Значение |
|---|---|
| Снапшот | `mpv-dev-x86_64-20261011-git-accb7b2821.7z` (shinchiro, 2026-10-11) |
| Внутри | `include/mpv/{client,render,render_gl,stream_cb}.h`, `libmpv-2.dll` (121 МБ), `libmpv.dll.a` |
| MD5 | `d7359779d1d635ec759cbdda6525b2c2` |
| SHA256 | `cf63b4ce66e03e5e70acf2648cbc3177656c77c5b9583e16d83efc58801182b7` |
| Расположение | `vendor/media_kit_libs_windows_video/windows/<имя архива>` |
| CMakeLists | `vendor/media_kit_libs_windows_video/windows/CMakeLists.txt` (блок `LIBMPV*`) |

Почему не распакованная dll: лимит GitHub — 100 МБ на файл, dll занимает 121 МБ; архив (31,5 МБ) проходит свободно.

### Как обновить версию

1. **Выбрать снапшот**: страница SourceForge `mpv-player-windows → libmpv`
   (https://sourceforge.net/projects/mpv-player-windows/files/libmpv/). Файл вида
   `mpv-dev-x86_64-YYYYMMDD-git-HASH.7z`. Брать **обычный x86_64** — не `-v3`
   (требует AVX2, отвалится на старых CPU), не `-gcc`, не `i686`.
2. **Скачать** (SourceForge отдаёт страницу с meta-refresh; из неё берётся прямая
   ссылка на зеркало, либо сразу `downloads.sourceforge.net` с `use_mirror`):
   ```powershell
   curl.exe -L -A "Mozilla/5.0" -o mpv-dev-x86_64-<DATE>-git-<HASH>.7z `
     "https://downloads.sourceforge.net/project/mpv-player-windows/libmpv/mpv-dev-x86_64-<DATE>-git-<HASH>.7z?use_mirror=altushost-bul"
   ```
   Если вернулась HTML-страница (~130 КБ) — взять из неё `<meta http-equiv="refresh" ... url="...">`
   и скачать по этому URL целиком.
3. **Проверить хеши и структуру**:
   ```powershell
   Get-FileHash <файл>.7z -Algorithm MD5
   Get-FileHash <файл>.7z -Algorithm SHA256
   & "C:\Program Files\7-Zip\7z.exe" l <файл>.7z
   ```
   Внутри должно быть: `include\mpv\{client.h,render.h,render_gl.h,stream_cb.h}`,
   `libmpv-2.dll`, `libmpv.dll.a`. Прямая распаковка `tar` не годится (не читает
   LZMA в 7z) — в сборке распаковывает `cmake -E tar`, формат совпадает с
   проверенным (2026-10-11 распакован им же успешно).
4. **Заменить файл**: положить новый .7z в
   `vendor/media_kit_libs_windows_video/windows/`, старый удалить.
5. **Обновить две константы** в `vendor/media_kit_libs_windows_video/windows/CMakeLists.txt`:
   `LIBMPV` (имя файла) и `LIBMPV_MD5`. Таблицу выше (`build.md`) тоже обновить.
6. **Проверить сборку**: `flutter build windows --release` локально или запуском
   `Windows build` workflow в Actions. При несовпадении MD5 CMake упадёт с
   `integrity check failed` — вернуться к шагу 3.

### История выбора схемы

Рассматривались: прямая ссылка SourceForge (отвергнуто: зеркала флапают —
риск в release-сборке; поэтому media-kit сам переливает снапшоты к себе) и
перелив в наш GitHub-релиз (рабочий вариант, но нужен одноразовый бутстрап
с `gh`). Выбран коммит архива: нулевое число подвижных частей, прецедент —
вендоренный macOS `Mpv.framework`. Цена: +31,5 МБ в репо на каждый обновлённый
снапшот. Побочный плюс свежего libmpv: чинит известный баг стокового бандла
(media-kit/media-kit#1441 — блокировка на subtitle rendition).
