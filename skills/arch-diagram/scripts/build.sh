#!/usr/bin/env bash
# 그림 원본(<이름>.json)으로 같은 폴더에 <이름>.svg를 만든다. <이름>.logos.json이 있으면 로고를 넣는다.
# 사용: build.sh <이름.json> [--png] [--html]     --png/--html: 그 파일도 원본 옆에 남긴다
# 미리보기 PNG 경로를 마지막 줄에 출력한다. Chrome을 못 찾으면 CHROME=<실행 파일>로 지정한다.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
SRC="${1:?사용: build.sh <이름.json> [--png] [--html]}"; shift
[ -f "$SRC" ] || { echo "파일 없음: $SRC" >&2; exit 1; }
PNG= HTML=
for a in "$@"; do case "$a" in --png) PNG=1;; --html) HTML=1;; *) echo "모르는 옵션: $a" >&2; exit 1;; esac; done
DIR=$(cd "$(dirname "$SRC")" && pwd); NAME=$(basename "$SRC" .json); SRC="$DIR/$NAME.json"; MAP="$DIR/$NAME.logos.json"

if [ -z "${CHROME:-}" ]; then
  for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" google-chrome chromium chromium-browser; do
    CHROME=$(command -v "$c") && break
  done
fi
CHROME=$(command -v "${CHROME:-}") || { echo "Chrome 또는 Chromium이 필요하다(찾지 못하면 CHROME=<실행 파일>)" >&2; exit 1; }  # Archify는 전체 경로를 요구한다

export ARCHIFY_CHROME="$CHROME" ARCHIFY_UPDATE_CHECK_DISABLED=1
PATHS=$("$HERE/setup.sh"); ARCHIFY=$(sed -n 1p <<<"$PATHS"); LOGOS=$(sed -n 2p <<<"$PATHS")
# 그림마다 임시 폴더를 따로 써서 여러 개를 동시에 만들어도 Archify 잠금이 겹치지 않는다
TMP=$(mktemp -d "${TMPDIR:-/tmp}/arch-diagram.XXXXXX")
if [ -f "$MAP" ]; then python3 "$HERE/logos.py" prepare "$SRC" "$MAP" "$TMP/$NAME.json"; else cp "$SRC" "$TMP/$NAME.json"; fi
TYPE=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["diagram_type"])' "$SRC")
QUALITY=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["meta"].get("quality_profile","showcase"))' "$SRC")

if ! node "$ARCHIFY/bin/archify.mjs" finalize "$TYPE" "$TMP/$NAME.json" "$TMP/$NAME.html" --quality "$QUALITY" --json >"$TMP/result.json" 2>"$TMP/err.txt"; then
  echo "Archify 검사 실패: $SRC" >&2
  python3 - "$TMP/result.json" >&2 <<'PY' || cat "$TMP/result.json" "$TMP/err.txt" >&2
import json, sys
r = json.load(open(sys.argv[1]))
for x in r["diagnostics"]:
    print(f"- {x['code']}: {x['message']}")
    print("  근거:", json.dumps(x.get("evidence"), ensure_ascii=False)[:500])
    for f in x.get("supportedFixes") or []:
        print("  고치는 법:", f[:500])
PY
  exit 1
fi
node "$ARCHIFY/bin/export-svg.mjs" "$TMP/$NAME.html" "$TMP/raw.svg" light >/dev/null
if [ -f "$MAP" ]; then python3 "$HERE/logos.py" apply "$TMP/raw.svg" "$MAP" "$TMP/$NAME.svg" "$DIR" "$HERE/../logos" "$LOGOS"; else mv "$TMP/raw.svg" "$TMP/$NAME.svg"; fi

read -r W H < <(python3 -c '
import sys, xml.etree.ElementTree as E
b = E.parse(sys.argv[1]).getroot().get("viewBox").split()
print(round(float(b[2])), round(float(b[3])))' "$TMP/$NAME.svg")
printf '<!doctype html><meta charset="utf-8"><body style="margin:0"><img src="%s.svg" style="display:block;width:%spx">' "$NAME" "$W" >"$TMP/view.html"
# Chrome이 캡처 뒤에도 끝나지 않을 때가 있어 파일이 생기면 직접 끝낸다
"$CHROME" --headless --disable-gpu --hide-scrollbars --user-data-dir="$TMP/chrome" --force-device-scale-factor=2 \
  --window-size="$W,$H" --screenshot="$TMP/$NAME.png" "file://$TMP/view.html" >/dev/null 2>&1 &
PID=$!
for _ in $(seq 60); do { [ -s "$TMP/$NAME.png" ] || ! kill -0 $PID 2>/dev/null; } && break; sleep 0.25; done
sleep 0.3; kill $PID 2>/dev/null || true; wait $PID 2>/dev/null || true
[ -s "$TMP/$NAME.png" ] || { echo "PNG 캡처 실패" >&2; exit 1; }

cp "$TMP/$NAME.svg" "$DIR/$NAME.svg"
[ -z "$PNG" ] || cp "$TMP/$NAME.png" "$DIR/$NAME.png"
[ -z "$HTML" ] || cp "$TMP/$NAME.html" "$DIR/$NAME.html"
echo "SVG: $DIR/$NAME.svg (${W}x${H})"
echo "미리보기: $TMP/$NAME.png"
