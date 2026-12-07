# goRO Roadmap

## 🎯 Цель
Сделать `goRO` идеальным read-only базисом с REST API, на котором потом будет построен `goRW`.

## 📋 Шаги
1. **Makefile**: `DEMO_APP ?= demo_ro` (чтобы демо не конфликтовало с `goRW`).
2. **Go (`main.go`)**:
   - Добавить ring buffer и `/api/logs`.
   - Добавить `/api/files` (через `repo.List`).
   - Добавить `/api/options`.
   - Добавить заглушки флагов `-storage-url` и `-log-level`.
3. **Java (`ServerService.java`)**:
   - Добавить `logv()` для отображения Java-логов в UI.
   - Оставить SAF только для чтения (`LIST`, `ATTR`, `READ`).
4. **Проверка**: `make demo` (создаёт `demo_ro`), тест `/api/logs` через `curl`.
5. **Push**: `git push origin main` (в `x2v0/goRO`).

6. **Token Auth**:
   - **Java**: генерация UUID в `ServerService`, сохранение в `SharedPreferences` (`KEY_TOKEN`), передача в Go через `-token`.
   - **Go**: флаг `-token`, middleware для проверки `Authorization: Bearer` или `?token=`.
   - **WebView**: инъекция `window.API_TOKEN` при загрузке страницы.

## 🧪 Тестирование (REST API)
Все тесты запускаются **без APK**, напрямую против Go-сервера.

- `make tests` — запустить все тесты (Python + Go).
- `make test-py` — Python-тесты (через `urllib`).
- `make test-go` — Go-тесты (через `net/http`).

**Что проверяют тесты:**
1. `401 Unauthorized` (без токена).
2. `200 OK` (токен в заголовке `Authorization: Bearer`).
3. `200 OK` (токен в query-параметре `?token=`).
4. `200 OK` (эндпоинт `/api/files` возвращает валидный JSON).

**Где лежат тесты:**
- `tests/test_api.py` — Python-скрипт.
- `tests/test_api_go/main.go` — Go-скрипт.
- `tests/test_api.sh` — Bash-скрипт (для ручной проверки).
