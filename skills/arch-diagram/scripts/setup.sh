#!/usr/bin/env bash
# Archify(고정 버전)와 기술 로고를 캐시에 받는다. 이미 있으면 바로 끝난다. build.sh가 알아서 부른다.
# 캐시: ${ARCH_DIAGRAM_HOME:-~/.cache/arch-diagram}
set -euo pipefail
ARCHIFY_TAG=v3.4.0
ARCHIFY_COMMIT=50e924bcff4a9c89feb831b3ba94539e9cd84f72
DIAGRAMS=0.25.1   # 로고 PNG가 들어 있는 Python 패키지
HOME_DIR="${ARCH_DIAGRAM_HOME:-$HOME/.cache/arch-diagram}"
for c in git node uv python3; do command -v "$c" >/dev/null || { echo "필요한 명령 없음: $c" >&2; exit 1; }; done
mkdir -p "$HOME_DIR"

A="$HOME_DIR/archify-$ARCHIFY_TAG"
if [ ! -d "$A" ]; then
  echo "Archify $ARCHIFY_TAG 받는 중" >&2
  TMP=$(mktemp -d "$HOME_DIR/tmp.XXXXXX")
  # 저장소 전체는 200MB가 넘어 스킬 폴더(archify/)만 받는다
  git -c advice.detachedHead=false clone -q --depth 1 --filter=blob:none --sparse --branch "$ARCHIFY_TAG" https://github.com/tt-a1i/archify.git "$TMP/a" 2>"$TMP/log" || { cat "$TMP/log" >&2; exit 1; }
  git -C "$TMP/a" sparse-checkout set archify
  # 태그가 옮겨졌으면 쓰지 않는다
  [ "$(git -C "$TMP/a" rev-parse HEAD)" = "$ARCHIFY_COMMIT" ] || { echo "Archify 커밋이 고정값과 다름. $TMP 확인" >&2; exit 1; }
  mv "$TMP/a" "$A"; rm "$TMP/log"; rmdir "$TMP"
fi

L="$HOME_DIR/logos-$DIAGRAMS"
if [ ! -d "$L" ]; then
  echo "기술 로고 받는 중" >&2
  TMP=$(mktemp -d "$HOME_DIR/tmp.XXXXXX")
  uv run -q --no-project --with "diagrams==$DIAGRAMS" --with pillow python - "$TMP/l" <<'PY'
import sys
from pathlib import Path
import diagrams
from PIL import Image
src = Path(diagrams.__file__).parent.parent / "resources"
for p in src.rglob("*.png"):
    out = Path(sys.argv[1]) / p.relative_to(src)
    out.parent.mkdir(parents=True, exist_ok=True)
    im = Image.open(p).convert("RGBA")
    im.thumbnail((96, 96))
    im.save(out)
PY
  mv "$TMP/l" "$L"; rmdir "$TMP"
fi
echo "$A/archify"
echo "$L"
