# goRO (goshell Read-Only)

Легкий базис для Android-приложений (WebView + Go + SAF read-only).
Размер APK: ~2.7 MB. Минимум разрешений.

## Варианты goshell

- **goRO** (этот репозиторий) — только чтение SAF, API `/api/files`, `/api/logs`.
- **goRW** — чтение + запись SAF, `/api/saf`, `/api/saf/pick`, запись файлов.
- **goshell-android** — старый референс (архив).

## Сборка

```bash
make demo  # скаффолдинг demo-приложения и сборка APK
```

---


**Go server inside Android APK** + **WebView UI** + **SAF bridge** —
without JNI, without NDK, without external permissions.

A reusable template for Android apps that:

- run any Go HTTP server as a `foreground service` (`lib<app>-server.so`),
- render UI in `WebView` against `http://127.0.0.1:<port>/`,
- access **Storage Access Framework** (user-chosen folders) via a
  `LocalServerSocket("@<app>-saf")` RPC bridge,
- import/share files via `ACTION_OPEN_DOCUMENT` / `ACTION_SEND`
  (no `READ_EXTERNAL_STORAGE`, no `MANAGE_EXTERNAL_STORAGE`).

## Quickstart

```bash
./scripts/init.sh myapp       # -> ~/gowrk/myapp/
cd ~/gowrk/myapp
make apk                      # -> build/myapp.apk
make install                  # -> termux-open build/myapp.apk
```

## What you get

```
<app>/
├── android/app/src/main/       # манифест, java, res
│   ├── AndroidManifest.xml
│   ├── java/x2v0/<app>/        # BaseMainActivity, MainActivity, ServerService, ...
│   └── res/values/             # strings.xml, styles.xml
├── shell/go/                   # переиспользуемое ядро (repository, server, safblob)
├── go/                         # код приложения (cmd/server/main.go)
├── content/                    # стартовый контент
├── Makefile                    # build / so / apk / install / clean
└── wta.yaml                    # конфиг сборки APK
```

## Layout of this repo

```
template/
├── android/app/src/main/       # shell Java + res + манифест ({{PKG_PATH}}, {{APP}})
├── go/                         # shell Go: pkg/{repository,server,rpc/safblob}
├── app/go/                     # app Go: cmd/server/main.go ({{MODULE}})
├── app/content/                # стартовый content/
├── Makefile.tmpl
└── wta.yaml.tmpl
scripts/
└── init.sh                     # scaffolding: template -> ~/gowrk/<app>/
examples/
├── notes/                      # минимальный пример
└── mdnote/                     # цель миграции
docs/
├── architecture.md
├── saf-protocol.md
└── permissions.md
```

## Status

Работает: `init.sh`, `make apk`, `make install` (termux-open), WebView + Go,
import (`ACTION_OPEN_DOCUMENT` -> `getExternalFilesDir("content")` + reload).
См. [`GOALS.md`](GOALS.md).

## License

MIT — see [`LICENSE`](LICENSE).

## 🔐 Безопасность (API Token)

Все эндпоинты `/api/*` защищены токеном (как в `mtapi`).
- Токен генерируется Java-стороной (`ServerService`) при первом запуске и хранится в `SharedPreferences`.
- Передаётся в Go-сервер через флаг `-token <TOKEN>`.
- Поддерживаются **два** способа передачи токена (проверяются по порядку):
  1. Заголовок `Authorization: Bearer <TOKEN>` (стандарт).
  2. Query-параметр `?token=<TOKEN>` (для WebView и `curl`).
- Если токен неверный или отсутствует — возвращается `401 Unauthorized`.
- WebView получает токен через `window.API_TOKEN` (инъекция).

## 🧪 Тесты (без APK)

Тесты проверяют REST API напрямую (сборка сервера под Termux + HTTP-запросы).
- `make tests` — запустить все тесты.
- `make test-py` — Python-тесты.
- `make test-go` — Go-тесты.
- `tests/test_api.sh` — Bash-скрипт (ручной запуск).

Эти тесты работают **без Android-устройства** (используют локальный Go-сервер).
