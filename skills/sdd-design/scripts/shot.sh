#!/bin/bash
# HTML 시안을 휴대폰(360px)과 데스크톱(1280px) 폭으로 캡처한다. 만든 PNG 경로를 출력한다.
#   shot.sh <시안.html>... [--height 900]
# Chrome은 창 폭을 500px보다 좁게 그리지 못하므로 iframe 안에 넣어 정확한 폭으로 찍는다.
set -euo pipefail
HEIGHT=900; FILES=()
while [ $# -gt 0 ]; do
  case "$1" in --height) HEIGHT="$2"; shift 2 ;; *) FILES+=("$1"); shift ;; esac
done
[ ${#FILES[@]} -gt 0 ] || { sed -n '2,3p' "$0"; exit 2; }
CHROME="${CHROME:-$(command -v google-chrome chromium 2>/dev/null | head -1 || true)}"
[ -n "$CHROME" ] || CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -x "$CHROME" ] || { echo "Chrome을 찾지 못함. CHROME=<경로>로 지정" >&2; exit 1; }
OUT="$(mktemp -d "${TMPDIR:-/tmp}/sdd-design.XXXXXX")"

shot() { # <html 절대 경로> <이름> <폭>
  local png="$OUT/$2-$3.png" page="$OUT/$2-$3.html" win=$(( $3 < 500 ? 500 : $3 ))
  printf '<!doctype html><meta charset="utf-8"><body style="margin:0;background:#888"><iframe src="file://%s" style="display:block;border:0;width:%spx;height:%spx"></iframe>' "$1" "$3" "$HEIGHT" > "$page"
  "$CHROME" --headless --disable-gpu --hide-scrollbars --allow-file-access-from-files --user-data-dir="$OUT/chrome-$2-$3" \
    --window-size="$win,$HEIGHT" --virtual-time-budget=2000 --screenshot="$png" "file://$page" >/dev/null 2>&1 &
  local pid=$!
  # Chrome이 캡처 뒤에도 끝나지 않을 때가 있어 파일이 생기면 직접 끝낸다
  for _ in $(seq 80); do { [ -s "$png" ] || ! kill -0 $pid 2>/dev/null; } && break; sleep 0.25; done
  sleep 0.3; kill $pid 2>/dev/null || true; wait $pid 2>/dev/null || true
  [ -s "$png" ] && echo "$png" || { echo "캡처 실패: $2 ($3px)" >&2; return 1; }
}

for f in "${FILES[@]}"; do
  [ -f "$f" ] || { echo "파일 없음: $f" >&2; exit 1; }
  abs="$(cd "$(dirname "$f")" && pwd)/$(basename "$f")"; name="$(basename "$f" .html)"
  shot "$abs" "$name" 360
  shot "$abs" "$name" 1280
done
