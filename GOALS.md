# GOALS — goshell-android

Универсальный шаблон для Android-приложений: **Go-сервер внутри APK** + **WebView UI** +
**SAF-мост без JNI/NDK** + **ноль external permissions**.
Модуль: `github.com/x2v0/goshell-android`. Порт по умолчанию: `8333`.

## Что уже работает

`./scripts/init.sh <app>` создаёт ~/gowrk/<app> с готовой структурой:

```
<app>/
├── android/app/src/main/          # манифест, java, res
│   ├── AndroidManifest.xml
│   ├── java/x2v0/<app>/           # BaseMainActivity, MainActivity, ServerService, ...
│   └── res/values/{strings,styles}.xml
├── shell/go/                      # переиспользуемое ядро (repository, server, safblob)
├── go/                            # код приложения (cmd/server/main.go)
├── content/index.md
├── Makefile                       # make apk -> build/<app>.apk
└── wta.yaml
```

- `make apk` собирает Go-бинарь, пакует в `jniLibs/`, собирает APK через `wta`.
- `make install` -> `termux-open build/<app>.apk` (правило #15).
- Go-сервер стартует как foreground service, WebView грузит `http://127.0.0.1:8333/`.
- Import: `ACTION_OPEN_DOCUMENT` -> `getExternalFilesDir("content")`, дубли -> `foo (1).md`,
  после импорта `webView.reload()` (без перезапуска сервера — нет гонки).
- Проверено на `~/gowrk/demo` и `~/gowrk/demo2`: сборка, установка, импорт стабильны.

## Открытые вопросы

- `LogsActivity`: сейчас читает `lastLog` в памяти. Нужен tail **файла**
  `getExternalFilesDir("logs")/<app>.log` + фильтры `[ All ][ ERROR ][ WARN ]`.
- SAF `Refresh()` виснет на 10s (см. `~/gowrk/mdnote/GOALS.md`). Две гипотезы:
  (A) `exec` раньше `startSafServer`, (B) `handleList("")` для корня SAF-tree.
- `template/app/go/cmd/server/main.go` — минимальный, расширять под приложение.

## Что дальше

1. **`examples/notes`** — минимальное приложение на shell (проверка init.sh end-to-end).
2. **Миграция `mdnote`** на shell: app-специфика (Goldmark, D2, BlobRepository, HTMLCache)
   остаётся в `app/`, `safblob` подключается через `-storage-url`.
3. **SAF `Refresh()`** — фикс после того, как Base/ServerService стабильны (сейчас стабильны).
4. **`docs/`** — architecture.md, saf-protocol.md, permissions.md.

## Правила

См. `RULES.md`. Python heredoc (**#0**), `cd` первой строкой (**#1**), без regexp (**#2**),
диагностика перед фиксом (**#3**), один шаг — один вывод (**#5**), построчные патчи (**#11**),
Termux/`~/` (**#555**), текстовые файлы построчно (**#12**), небольшие файлы `cat` целиком (**#14**),
APK — всегда `termux-open` (**#15**).
