#!/bin/bash
# vendor/의 외부 스킬을 upstream과 맞춘다. 목록과 고정 커밋은 vendor/vendor.json.
#   sync-vendor.sh                  바뀐 내용과 크기만 보여준다 (파일은 그대로)
#   sync-vendor.sh --apply [이름…]  확인한 스킬을 최신 커밋으로 바꾼다
#   sync-vendor.sh --verify         vendor/가 고정 커밋의 원본과 같은지 확인한다
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LIST="$ROOT/vendor/vendor.json"
MODE=check
case "${1:-}" in
  '') ;;
  --apply) MODE=apply; shift ;;
  --verify) MODE=verify; shift ;;
  *) sed -n '2,5p' "$0"; exit 2 ;;
esac
command -v jq >/dev/null || { echo "jq가 필요합니다" >&2; exit 1; }
for want in "$@"; do
  jq -e --arg n "$want" 'any(.skills[]; .name == $n)' "$LIST" >/dev/null || { echo "vendor.json에 없는 이름: $want" >&2; exit 2; }
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export GIT_TERMINAL_PROMPT=0

# 스킬 폴더만 꺼낸다. 폴더에 라이선스가 없으면 저장소 루트의 것을 함께 둔다.
extract() { # <git dir> <commit> <path> <out>
  if git -C "$1" ls-tree -r "$2" -- "$3" | grep -qE '^(120000|160000)'; then
    echo "심볼릭 링크나 서브모듈이 들어 있음: $3" >&2; return 1
  fi
  mkdir -p "$4.raw" "$4"
  git -C "$1" archive "$2" "$3" | tar -x -C "$4.raw"
  cp -R "$4.raw/$3/." "$4/"
  [ -f "$4/SKILL.md" ] || { echo "SKILL.md가 없음: $3" >&2; return 1; }
  if ! ls "$4" | grep -qi '^license'; then
    local lic
    lic="$(git -C "$1" ls-tree --name-only "$2" | grep -i '^license' | head -1 || true)"
    [ -z "$lic" ] || git -C "$1" show "$2:$lic" > "$4/LICENSE"
  fi
}

# 스킬 하나의 고정 커밋(old)과 최신 커밋(new)을 받는다. 스킬끼리 병렬로 실행된다.
fetch() { # <name> <repo> <path> <ref> <commit>
  local g="$TMP/$1/git"
  git init -q "$g"
  git -C "$g" remote add origin "https://github.com/$2.git"
  if [ -n "$5" ]; then
    git -C "$g" fetch -q --depth 1 origin "$5"
    extract "$g" "$5" "$3" "$TMP/$1/old"
  fi
  if [ "$MODE" != verify ]; then
    git -C "$g" fetch -q --depth 1 origin "$4"
    git -C "$g" rev-parse FETCH_HEAD > "$TMP/$1/sha"
    extract "$g" FETCH_HEAD "$3" "$TMP/$1/new"
  fi
}

jq -r '.skills[] | [.name, .repo, .path, .ref, .commit] | join("|")' "$LIST" > "$TMP/list"
while IFS='|' read -r name repo path ref commit; do
  if [ $# -gt 0 ] && [[ " $* " != *" $name "* ]]; then continue; fi
  mkdir -p "$TMP/$name"
  echo "$name|$repo|$path|$commit" >> "$TMP/targets"
  ( set -e; fetch "$name" "$repo" "$path" "$ref" "$commit"; touch "$TMP/$name/ok" ) 2> "$TMP/$name/err" &
done < "$TMP/list"
wait

size() { find "$1" -name '*.md' -exec cat {} + | wc -c | tr -d ' '; }
FAIL=0
while IFS='|' read -r name repo path commit; do
  dir="$ROOT/vendor/$name"; t="$TMP/$name"
  if [ ! -f "$t/ok" ]; then
    echo "✗ $name: 받지 못함"; sed 's/^/    /' "$t/err"; FAIL=1; continue
  fi
  # 고정 커밋과 다르면 누가 vendor/를 직접 고친 것이다. 덮어쓰지 않는다.
  if [ -n "$commit" ] && [ -d "$dir" ] && ! diff -r "$t/old" "$dir" > "$t/local"; then
    echo "✗ $name: 원본과 다름 (직접 고친 내용이 있음)"; sed 's/^/    /' "$t/local"; FAIL=1; continue
  fi
  if [ -z "$commit" ] && [ -e "$dir" ]; then
    echo "✗ $name: vendor/$name이 이미 있는데 고정 커밋이 없음"; FAIL=1; continue
  fi
  if [ "$MODE" = verify ]; then
    if [ -d "$dir" ] && [ -n "$commit" ]; then echo "✔ $name: 원본과 같음 (${commit:0:7})"
    else echo "✗ $name: 아직 받지 않음"; FAIL=1; fi
    continue
  fi
  sha="$(cat "$t/sha")"
  if [ -d "$dir" ] && diff -r "$dir" "$t/new" >/dev/null; then
    echo "= $name: 최신"; continue
  fi
  before=0; [ ! -d "$dir" ] || before="$(size "$dir")"
  echo "↑ $name: ${commit:0:7} → ${sha:0:7}, 문서 ${before} → $(size "$t/new") bytes"
  if [ "$MODE" = check ]; then
    if [ -n "$commit" ]; then
      echo "    https://github.com/$repo/compare/${commit:0:12}...${sha:0:12}"
      diff -ruN "$t/old" "$t/new" | sed "s#$t/##g" || true
    fi
    continue
  fi
  rm -rf "$dir"; cp -R "$t/new" "$dir"
  jq --arg n "$name" --arg c "$sha" '(.skills[] | select(.name == $n) | .commit) = $c' "$LIST" > "$TMP/next.json"
  # 한 줄에 스킬 하나인 모양을 유지한다 (diff를 읽기 쉽게)
  { echo '{'; echo '  "skills": ['
    jq -c '.skills[]' "$TMP/next.json" | sed -e 's/","/", "/g' -e 's/":"/": "/g' -e 's/^{/    { /' -e 's/}$/ }/' -e '$!s/$/,/'
    echo '  ]'; echo '}'; } > "$LIST"
done < "$TMP/targets"
exit $FAIL
