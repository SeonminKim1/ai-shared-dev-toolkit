---
name: sdd-idea
description: 두서없는 아이디어 메모를 서비스 개요(docs/overview.md), 기능 순서(docs/roadmap.md), CLAUDE.md 요구사항으로 정리하는 스킬. 새 프로젝트를 시작할 때나 큰 방향·단계를 다시 짤 때 쓴다. 사용자가 직접 호출했을 때만 사용한다.
argument-hint: <메모 또는 메모 파일 경로>
disable-model-invocation: true
---

# /sdd-idea

대상: $ARGUMENTS

메모를 `/sdd-feat`으로 하나씩 만들 수 있는 기능 목록까지 바꾼다. 코드는 쓰지 않는다. 문서별 역할은 `.claude/skills/sdd-feat/process.md`의 "프로젝트 문서"를 따른다.

## 사용법
```
/sdd-idea 동네 카페 주문 앱. 줄 안 서고 미리 주문...   # 메모를 그대로 붙인다
/sdd-idea docs/reference/memo.md                       # 메모 파일
/sdd-idea 결제를 정기 구독으로 바꾸고 싶어              # 이미 개요가 있으면 고치기
```

## 1. 읽기
- 메모와 `CLAUDE.md`, `docs/overview.md`, `docs/roadmap.md`(있으면)를 읽는다. 개요가 이미 있으면 **고치기**: 바뀌는 부분만 묻고 고친다. 끝난 기능의 기록은 지우지 않는다.
- 메모에서 정해진 것, 서로 부딪히는 것, 빠진 것을 나눈다. 찾아보면 아는 사실은 묻지 않고 직접 확인한다.

## 2. 질문
`.claude/vendor/grilling/SKILL.md`에서 "앞선 결정이 끝난 것만 묶어서 묻기"와 "추천 답 함께 주기"만 쓴다. 나머지는 아래를 따른다.
- AskUserQuestion으로 한 번에 최대 4개, 추천을 첫 번째 선택지로 둔다. **최대 3번**까지만 묻는다.
- 바꾸기 어려운 것부터 묻는다: 누구의 어떤 문제인가 → 첫 버전에 꼭 있어야 하는 것과 뺄 것 → 돈·권한·개인정보 규칙 → 스택·배포.
- 남은 것은 가정으로 적고 개요의 "확인 필요"에 둔다.

## 3. 개요
`templates/overview.md`로 `docs/overview.md`를 쓰고 확인받는다. "하지 않을 것"을 비워 두지 않는다. 메모에 있었지만 뺀 것은 여기에 적어 사라지지 않게 한다.

## 4. 로드맵
`templates/roadmap.md`로 `docs/roadmap.md`를 쓰고 확인받는다.
- 기능 하나는 `/sdd-feat` 한 번에 끝낼 크기로 나누고, `process.md`의 접두사(`api-`·`ui-`·`component-`·`domain-`)로 이름 짓는다. API와 화면이 함께 필요하면 둘로 나눈다.
- 단계마다 **끝나면 사용자가 해 볼 수 있는 것**이 하나 있어야 한다. 첫 단계는 가장 핵심인 흐름 하나를 처음부터 끝까지 잇는다.
- 화면이 있으면 첫 `ui-` 기능을 `ui-design-system`(디자인 값과 공통 컴포넌트)으로 둔다. 나중에 하면 이미 만든 화면을 모두 다시 고치게 된다.
- "시작 문장"은 `/sdd-feat` 뒤에 그대로 붙여 쓸 수 있게 쓴다.

## 5. CLAUDE.md
루트 `CLAUDE.md`의 `## 프로젝트 개요`(1~2줄, `docs/overview.md`·`docs/roadmap.md` 위치)와 `## 서비스 요구사항`(여러 기능이 지킬 규칙)을 채운다. 파일이 없으면 이 두 절만으로 만든다(나머지는 `/sdd-init-<stack>`이 더한다). 개요에 쓴 내용을 되풀이하지 않는다.

## 6. 보고
만든 문서, 가정으로 둔 것, 다음 명령을 알린다: 새 프로젝트면 `/sdd-init-<stack>` → 화면이 있으면 `/sdd-design` → 로드맵 첫 기능의 `/sdd-feat <시작 문장>`.
