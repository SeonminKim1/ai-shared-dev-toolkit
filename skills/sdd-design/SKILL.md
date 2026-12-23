---
name: sdd-design
description: 화면 시안을 여러 개 만들어 비교하고, 고른 방향을 디자인 기준 문서(docs/ui-design.md)로 정하는 스킬. 프로젝트를 세팅하기 전이나 디자인을 바꿀 때 쓴다. 사용자가 직접 호출했을 때만 사용한다.
argument-hint: <원하는 분위기, 참고 서비스, 바꿀 점>
disable-model-invocation: true
---

# /sdd-design

대상: $ARGUMENTS

코드를 쓰기 전에 화면의 모양을 정한다. 결과는 `docs/ui-design.md` 하나이고, 이후 모든 `ui-` 기능이 이 문서를 따른다. 앱 코드는 고치지 않는다.

## 1. 읽기
- `docs/roadmap.md`의 목표·범위와 `ui-` 기능, `CLAUDE.md`, `docs/reference/`의 참고 이미지를 읽는다. 로드맵이 없으면 서비스와 대상 사용자를 먼저 묻는다.
- `docs/ui-design.md`가 있으면 **고치기**: 바꿀 부분만 시안으로 비교한다. 화면이 이미 있으면 지금 화면을 캡처해 함께 본다.
- `.claude/vendor/frontend-design/SKILL.md`를 읽는다. 사용자가 말한 방향, `CLAUDE.md`, 이 파일이 우선이다.

## 2. 질문
AskUserQuestion으로 한 번, 최대 3개만 묻는다. 이미 아는 것은 묻지 않는다.
- 참고하고 싶은 서비스나 분위기
- 주로 쓰는 기기와 상황(휴대폰에서 잠깐 / 데스크톱에서 오래)
- 피하고 싶은 모양

## 3. 시안
가장 자주 쓰는 화면 하나를 골라 시안 3개를 만든다(고치기면 2개).
- `docs/ui-design-drafts/a.html`, `b.html`, `c.html`: 파일 하나로 열리는 HTML. 외부 스크립트는 쓰지 않는다.
- **색만 바꾼 시안은 안 된다.** 배치, 정보 밀도, 글꼴 느낌이 서로 달라야 한다. 업무용 화면이면 한 개는 익숙하고 촘촘한 배치로 둔다.
- 실제로 나올 법한 한국어 내용을 넣고, 긴 이름과 빈 목록 같은 경우도 하나씩 보인다.
- `<스킬 디렉터리>/scripts/shot.sh docs/ui-design-drafts/*.html`로 360px과 1280px을 캡처하고, 출력된 PNG를 Read로 직접 본다(긴 화면은 `--height`). 360px 그림의 오른쪽 회색은 빈 영역이다. 겹침, 잘림, 가로 스크롤, 읽기 어려운 대비를 고친 뒤 보여 준다.
- 시안마다 파일 경로와 "어떤 점이 다르고 언제 맞는지"를 한 줄로 알리고, 추천을 하나 고른다. 섞어서 고를 수 있다고 알린다.

## 4. 정하기
고른 시안을 의견대로 고친다. 확정되면 `templates/ui-design.md`로 `docs/ui-design.md`를 쓰고, 최종 시안만 `docs/ui-design.html`로 남긴 뒤 `docs/ui-design-drafts/`를 지운다. 문서의 값과 시안의 값은 같아야 한다.

## 5. 커밋과 보고
- 확인받고 `main`에 `docs: 화면 디자인 기준`으로 커밋한다.
- 화면 코드가 아직 없으면 먼저 `/sdd-init-<stack>`을 알린다.
- 다음 명령을 알린다. 처음이면 `/sdd-feat ui-design-system`(디자인 값과 공통 컴포넌트를 코드로), 고치기면 `/sdd-feat ui-design-system <바뀐 점>`. 로드맵에 없으면 첫 `ui-` 기능으로 넣자고 제안한다.
- 이미 만든 화면이 새 기준과 다르면 목록만 알린다.
