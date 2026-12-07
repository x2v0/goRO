#!/data/data/com.termux/files/usr/bin/bash
# init.sh — создаёт новое приложение из шаблона goshell-android.
#
# Использование: ./scripts/init.sh <app-name> [port]
#   app-name : имя приложения (например, notes) -> ~/gowrk/notes
#   port     : порт Go-сервера (по умолчанию 8333)
#
# Что делает:
#   1. Копирует template/ -> ~/gowrk/<app>/
#   2. Переименовывает .tmpl -> рабочие файлы
#   3. Заменяет {{APP}}, {{PKG}}, {{MODULE}}, {{PORT}} и т.д.
#   4. Сливает shell + app в стандартную Android-структуру:
#        android/app/src/main/{java,res,AndroidManifest.xml}
#        shell/go/   <- переиспользуемое ядро
#        go/         <- код приложения
#        content/    <- стартовый контент
#   5. go mod tidy
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "usage: $0 <app-name> [port]" >&2
    exit 1
fi

APP="$1"
PORT="${2:-8333}"
PKG="x2v0.${APP}"
PKG_PATH="x2v0/${APP}"
MODULE="github.com/x2v0/${APP}"
MIN_API="26"
TARGET_API="34"

HERE="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${HOME}/gowrk/${APP}"

if [ -e "$DEST" ]; then
    echo "error: $DEST already exists" >&2
    exit 1
fi

echo "[+] copy $HERE/template -> $DEST"
mkdir -p "$DEST"
cp -r "$HERE/template/." "$DEST/"

# --- подстановка {{...}} ---
subst_file() {
    local f="$1"
    python3 - "$f" "$APP" "$PKG" "$PKG_PATH" "$MODULE" "$PORT" "$MIN_API" "$TARGET_API" << 'PY'
import io, sys
path, app, pkg, pkg_path, module, port, min_api, target_api = sys.argv[1:9]
with io.open(path, "r", encoding="utf-8") as f:
    s = f.read()
s = (s.replace("{{APP}}", app)
      .replace("{{PKG_PATH}}", pkg_path)
      .replace("{{PKG}}", pkg)
      .replace("{{MODULE}}", module)
      .replace("{{PORT}}", port)
      .replace("{{MIN_API}}", min_api)
      .replace("{{TARGET_API}}", target_api))
with io.open(path, "w", encoding="utf-8") as f:
    f.write(s)
PY
}

echo "[+] substitute placeholders"
find "$DEST" -type f \( -name '*.java' -o -name '*.go' -o -name '*.tmpl' -o -name '*.xml' -o -name 'go.mod' -o -name 'Makefile.tmpl' \) -print0 |
    while IFS= read -r -d '' f; do
        subst_file "$f"
    done

# --- .tmpl -> рабочие имена ---
echo "[+] .tmpl -> final"
mv "$DEST/android/app/src/main/AndroidManifest.xml.tmpl" \
   "$DEST/android/app/src/main/AndroidManifest.xml"
mv "$DEST/wta.yaml.tmpl" "$DEST/wta.yaml"
mv "$DEST/Makefile.tmpl" "$DEST/Makefile"

# --- {{PKG_PATH}} -> x2v0/<app> ---
echo "[+] java package path: $PKG_PATH"
mkdir -p "$DEST/android/app/src/main/java/$(dirname "$PKG_PATH")"
mv "$DEST/android/app/src/main/java/{{PKG_PATH}}" \
   "$DEST/android/app/src/main/java/$PKG_PATH"

# --- shell/go + go/ ---
echo "[+] shell/go + go/"
mkdir -p "$DEST/shell"
mv "$DEST/go" "$DEST/shell/go"
mv "$DEST/app/go" "$DEST/go"

# --- content/ ---
echo "[+] content/"
mv "$DEST/app/content" "$DEST/content"
rm -rf "$DEST/app"

# --- go mod tidy (после всех mv) ---
echo "[+] go mod tidy"
( cd "$DEST/shell/go" && go mod tidy ) || true
( cd "$DEST/go" && go mod tidy ) || true

echo "[+] done: $DEST"
echo "    next: cd $DEST && make apk"
