# notes — минимальное приложение на goshell-android

Проверка шаблона end-to-end: `init.sh` -> `make apk` -> `termux-open`.

## Быстрый старт

```bash
# из корня goshell-android
make demo DEMO_APP=notes
```

Это создаст `~/gowrk/notes/`, соберёт APK и откроет системный установщик.

## Вручную

```bash
./scripts/init.sh notes
cd ~/gowrk/notes
make apk
make install          # termux-open build/notes.apk
```

## Что внутри

`notes` — это голый shell без кастомизации:

- Go-сервер: `go/cmd/server/main.go` — `/`, `/healthz`, `/-/reload`, `/-/logs`.
- UI: `MainActivity extends BaseMainActivity` — WebView + Logs + Import, без доп. кнопок.
- Контент: `content/index.md` — стартовый файл.

Чтобы сделать своё приложение — переопредели `MainActivity.onCreateBody(root)`
(добавь кнопки) и маршруты в `go/cmd/server/main.go`.
