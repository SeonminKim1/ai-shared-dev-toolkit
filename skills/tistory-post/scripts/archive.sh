#!/bin/zsh
# 끝난 글을 archive/<slug>/로 옮기고 meta.md에 상태를 적는다. 발행 URL을 주면 발행본을 최종본으로 post.html에 동기화한다.
# usage:
#   archive.sh <slug> <발행 URL>        발행 완료 (예: archive.sh cloud-native-kopf https://yubi5050.tistory.com/435)
#   archive.sh <slug> --hold "<이유>"   보류 (발행 안 하고 당분간 안 쓸 글)
# 결과:
#   topics/<slug>.md, topics/<slug>/*  → archive/<slug>/topic/
#   posts/<slug>/*                     → archive/<slug>/post/   (이미 archive에 있으면 이동 생략)
#   meta.md `- 유형:` 위에 `- 상태: 발행 <URL>` 또는 `- 상태: 보류 (<이유>, <날짜>)`
#   발행 URL이면: 기존 초안 → post.draft.html, 발행본 본문 → post.html (이미지는 [이미지: 파일명 / 캡션]),
#                meta.md 1번 제목을 발행 제목으로, preview.html 재생성
set -e
ROOT="${TISTORY_ROOT:-$PWD}"
SLUG="${1:?usage: archive.sh <slug> <URL | --hold 이유>}"
ARG="${2:?usage: archive.sh <slug> <URL | --hold 이유>}"
HERE="${0:A:h}"
DST="$ROOT/archive/$SLUG"
TODAY=$(date +%Y-%m-%d)

if [[ "$ARG" == --hold ]]; then
  STATUS="보류 (${3:-이유 없음}, $TODAY)"; URL=""
elif [[ "$ARG" == http* ]]; then
  STATUS="발행 $ARG"; URL="$ARG"
else
  echo "두 번째 인자는 발행 URL 또는 --hold" >&2; exit 1
fi

# 1) 이동
mkdir -p "$DST/post"
if [[ -d "$ROOT/posts/$SLUG" ]]; then
  rm -f "$ROOT/posts/$SLUG/.DS_Store"
  mv "$ROOT/posts/$SLUG"/* "$DST/post/" && rmdir "$ROOT/posts/$SLUG"
fi
if [[ -e "$ROOT/topics/$SLUG.md" || -d "$ROOT/topics/$SLUG" ]]; then
  mkdir -p "$DST/topic"
  [[ -f "$ROOT/topics/$SLUG.md" ]] && mv "$ROOT/topics/$SLUG.md" "$DST/topic/"
  if [[ -d "$ROOT/topics/$SLUG" ]]; then
    rm -f "$ROOT/topics/$SLUG/.DS_Store"
    mv "$ROOT/topics/$SLUG"/* "$DST/topic/" && rmdir "$ROOT/topics/$SLUG"
  fi
fi
[[ -f "$DST/post/meta.md" ]] || { echo "meta.md 없음: $DST/post/meta.md" >&2; exit 1; }

# 2) 발행본 받기
PAGE=""
if [[ -n "$URL" ]]; then
  PAGE=$(mktemp)
  curl -sfL -A "Mozilla/5.0" "$URL" -o "$PAGE" || { echo "발행본을 받지 못함: $URL" >&2; exit 1; }
fi

# 3) meta.md 상태·제목, post.html 동기화
python3 -I - "$DST/post" "$STATUS" "$PAGE" "$TODAY" <<'PY'
import re, sys, shutil, html
from pathlib import Path
post, status, page, today = Path(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4]
meta = post / "meta.md"
m = meta.read_text(encoding="utf-8")

# 상태 줄 (있으면 교체)
if re.search(r"^- 상태:.*$", m, re.M):
    m = re.sub(r"^- 상태:.*$", f"- 상태: {status}", m, count=1, flags=re.M)
elif "\n- 유형:" in m:
    m = m.replace("\n- 유형:", f"\n- 상태: {status}\n- 유형:", 1)
else:
    m = m.rstrip() + f"\n\n- 상태: {status}\n"

if page:
    s = Path(page).read_text(encoding="utf-8")
    i = s.find('contents_style"')
    if i < 0:
        sys.exit("본문 영역(contents_style)을 찾지 못함")
    start = s.index(">", i) + 1
    depth, end = 1, None
    for t in re.finditer(r"<div\b|</div>", s[start:]):
        depth += 1 if t.group() == "<div" else -1
        if depth == 0:
            end = start + t.start(); break
    body = s[start:end].strip()

    def img(mm):
        f = mm.group(0)
        fn = re.search(r'data-filename="([^"]*)"', f)
        cap = re.search(r"<figcaption>(.*?)</figcaption>", f, re.S)
        alt = re.search(r'data-alt="([^"]*)"', f)
        c = (cap.group(1) if cap else alt.group(1) if alt else "").strip()
        return f'<p data-ke-size="size16">[이미지: {fn.group(1) if fn else "image"} / {c}]</p>'
    body = re.sub(r"<p>\s*<figure class=\"imageblock.*?</figure>\s*</p>", img, body, flags=re.S)
    body = re.sub(r"<figure class=\"imageblock.*?</figure>", img, body, flags=re.S)

    if (post / "post.html").exists() and not (post / "post.draft.html").exists():
        shutil.copy(post / "post.html", post / "post.draft.html")
    (post / "post.html").write_text(body.rstrip() + "\n", encoding="utf-8")

    title = html.unescape(re.search(r"<title>(.*?)</title>", s, re.S).group(1)).strip()
    # 제목 후보: 발행 제목을 1번으로, 나머지는 번호만 밀기
    head, _, rest = m.partition("\n\n")
    lines = head.split("\n")
    if lines and lines[0].startswith("# 제목"):
        olds = [re.sub(r"^\d+\.\s*", "", l).replace(" ← 추천", "").replace(" ← 발행 제목", "") for l in lines[1:] if l.strip()]
        olds = [t for t in olds if t != title]
        head = "\n".join(["# 제목", f"1. {title} ← 발행 제목"] + [f"{n}. {t}" for n, t in enumerate(olds, 2)])
        m = head + "\n\n" + rest
    m = m.rstrip() + f"\n- {today}: 발행본을 최종본으로 post.html 동기화 (초안은 post.draft.html)\n"
    print(f"title: {title}")

meta.write_text(m, encoding="utf-8")
print(f"status: {status}")
PY
[[ -n "$PAGE" ]] && rm -f "$PAGE"

# 4) 미리보기 재생성
[[ -f "$DST/post/post.html" ]] && "$HERE/preview.sh" "$SLUG" --no-open </dev/null >/dev/null
echo "archived: $DST"
[[ -f "$DST/post/post.draft.html" && -n "$URL" ]] && echo "diff: $DST/post/post.draft.html ↔ post.html"
exit 0
