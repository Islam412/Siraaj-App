#!/usr/bin/env bash
# Siraaj — تشغيل نسخة الويب على اللاب / Run the local web build on the laptop.
#
# الاستخدام:
#   ./run.sh              # يشغّل نسخة build/web على http://127.0.0.1:8080 ويفتح المتصفح
#   ./run.sh --build      # يعيد بناء نسخة الويب أولاً ثم يشغّلها
#   ./run.sh --no-open    # يشغّل السيرفر بدون فتح المتصفح
#   ./run.sh --lan        # يفتح السيرفر على شبكة الواي فاي (للهواتف + المزامنة)
#   ./run.sh --stop       # يوقف السيرفر المحلي
#   PORT=9000 ./run.sh    # تغيير المنفذ
#
# ملاحظة: إذا لم تكن نسخة build/web موجودة يتم بناؤها تلقائياً.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8080}"
WEB_DIR="$ROOT_DIR/build/web"
PID_FILE="$ROOT_DIR/.run.pid"
LOG_FILE="$ROOT_DIR/.run.log"
FLUTTER_BIN="${FLUTTER_BIN:-}"

if [ -z "$FLUTTER_BIN" ]; then
  if command -v flutter >/dev/null 2>&1; then
    FLUTTER_BIN="$(command -v flutter)"
  elif [ -x "/home/islam/development/flutter/bin/flutter" ]; then
    FLUTTER_BIN="/home/islam/development/flutter/bin/flutter"
  fi
fi

REBUILD=0
OPEN_BROWSER=1
STOP_ONLY=0
LAN=0

for arg in "$@"; do
  case "$arg" in
    --build|--rebuild|-b) REBUILD=1 ;;
    --no-open) OPEN_BROWSER=0 ;;
    --lan) LAN=1 ;;
    --stop) STOP_ONLY=1 ;;
    -h|--help)
      sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "خيار غير معروف: $arg (استخدم --help)" >&2
      exit 2
      ;;
  esac
done

stop_server() {
  if [ -f "$PID_FILE" ]; then
    local old_pid
    old_pid="$(cat "$PID_FILE" 2>/dev/null || true)"
    if [ -n "$old_pid" ] && kill -0 "$old_pid" 2>/dev/null; then
      kill "$old_pid" 2>/dev/null || true
      sleep 0.3
      kill -9 "$old_pid" 2>/dev/null || true
    fi
    rm -f "$PID_FILE"
  fi
  # إن كان هناك سيرفر قديم على نفس المنفذ
  if command -v fuser >/dev/null 2>&1; then
    fuser -k "${PORT}/tcp" >/dev/null 2>&1 || true
  fi
}

if [ "$STOP_ONLY" = "1" ]; then
  stop_server
  echo "تم إيقاف السيرفر المحلي (المنفذ $PORT)."
  exit 0
fi

if [ "$REBUILD" = "1" ] || [ ! -f "$WEB_DIR/index.html" ]; then
  if [ -z "$FLUTTER_BIN" ] || [ ! -x "$FLUTTER_BIN" ]; then
    echo "لم يتم العثور على flutter. اضبط FLUTTER_BIN أو أضف flutter إلى PATH." >&2
    exit 1
  fi
  echo "⏳ بناء نسخة الويب (flutter build web --release)..."
  (cd "$ROOT_DIR" && "$FLUTTER_BIN" build web --release --no-web-resources-cdn)
fi

if [ ! -f "$WEB_DIR/index.html" ]; then
  echo "نسخة build/web غير موجودة. شغّل: ./run.sh --build" >&2
  exit 1
fi

if [ "$LAN" = "1" ]; then
  HOST="0.0.0.0"
fi
DISPLAY_HOST="$HOST"
if [ "$HOST" = "0.0.0.0" ]; then
  DISPLAY_HOST="127.0.0.1"
fi

stop_server

echo "🚀 تشغيل Siraaj + خادم المزامنة على http://${DISPLAY_HOST}:${PORT}/"
if [ "$HOST" = "0.0.0.0" ]; then
  LAN_IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
  if [ -n "$LAN_IP" ]; then
    echo "📱 من الهواتف على نفس الشبكة: http://${LAN_IP}:${PORT}/"
  else
    echo "📱 من الهواتف على نفس الشبكة: http://<IP-اللاب>.:${PORT}/"
  fi
fi
mkdir -p "$ROOT_DIR/data"
nohup python3 "$ROOT_DIR/tools/sync_server.py" \
  --host "$HOST" --port "$PORT" --web-dir "$WEB_DIR" \
  --state "$ROOT_DIR/data/sync_state.json" \
  >"$LOG_FILE" 2>&1 &
SERVER_PID=$!
echo "$SERVER_PID" >"$PID_FILE"

# انتظار جاهزية السيرفر (حتى 15 ثانية)
READY=0
for _ in $(seq 1 75); do
  if python3 - "$HOST" "$PORT" >/dev/null 2>&1 <<'PY'
import sys, urllib.request
host, port = sys.argv[1], sys.argv[2]
try:
    with urllib.request.urlopen(f"http://{host}:{port}/", timeout=1) as r:
        sys.exit(0 if r.status < 500 else 1)
except Exception:
    sys.exit(1)
PY
  then
    READY=1
    break
  fi
  sleep 0.2
done

if [ "$READY" != "1" ]; then
  echo "فشل تشغيل السيرفر. راجع السجل: $LOG_FILE" >&2
  exit 1
fi

if [ -f "$WEB_DIR/version.json" ]; then
  echo "الإصدار: $(cat "$WEB_DIR/version.json")"
fi
echo "PID: $SERVER_PID · السجل: $LOG_FILE · للإيقاف: ./run.sh --stop"

if [ "$OPEN_BROWSER" = "1" ]; then
  if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "http://${HOST}:${PORT}/" >/dev/null 2>&1 &
  elif command -v gio >/dev/null 2>&1; then
    gio open "http://${DISPLAY_HOST}:${PORT}/" >/dev/null 2>&1 &
  else
    echo "افتح المتصفح يدوياً على: http://${DISPLAY_HOST}:${PORT}/"
  fi
fi
