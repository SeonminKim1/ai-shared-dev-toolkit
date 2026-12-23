# sdd-feat

기능 하나를 SDD 5단계로 개발하는 스킬. 사용법과 전체 프로세스는 [루트 README](../../README.md)에 있고, 여기에는 상세 내용만 둔다.

<br>

## 단계별 산출물

문서는 `docs/NNN-<feature-name>/`에 쌓인다.

| 단계 | 답하는 질문 | 산출물 |
|---|---|---|
| 1. PRD | 왜, 무엇을 만드나? | `prd.md` |
| 2. SPEC | 어떻게 동작하나? | `spec.md` |
| 3. PLAN | 코드 어디를 바꾸나? | `plan.md` |
| 4. TASK | 어떤 순서로 하나? | `task.md` |
| 5. IMPLEMENT | 제대로 동작하나? | 코드, `implement.md` |

기능 이름에는 종류를 나타내는 접두사를 붙인다.

| 접두사 | 종류 | 예 |
|---|---|---|
| `api-` | HTTP API | `api-order-create` |
| `ui-` | 화면 | `ui-order-form` |
| `domain-` | 도메인 모델, 순수 로직 | `domain-order` |
| `component-` | 백그라운드 작업, 스크립트 | `component-order-sync` |

<br>

## 변경 크기별 절차

| 변경 | 시작 단계 | 문서 확인 |
|---|---|---|
| 새 기능 | PRD | 단계마다 (4번) |
| 작은 기능 (기존 규칙만 재사용) | PRD | PRD·SPEC, PLAN·TASK로 묶어 2번 |
| 기존 기능의 동작 변경 | SPEC | 바뀐 문서마다 |
| 버그, 문구 수정 | IMPLEMENT | 없음 |

구현 작업은 크기와 상관없이 하나 끝날 때마다 확인받는다.

<br>

## 개발 중 변경

| 바뀐 것 | 방법 |
|---|---|
| 현재 기능의 동작 | 명세를 먼저 수정하고 이어서 구현 |
| 현재 기능과 무관한 추가 | 로드맵의 다음 마일스톤에 넣고 계속 개발 |
| 우선순위, 범위 | 현재 기능을 끝낸 뒤 `/sdd-idea <변경 내용>` |
| 서비스 방향 | 개발을 멈추고 `/sdd-idea <변경 내용>` |
| 디자인 | `/sdd-design <변경 내용>` |

<br>

## 파일

| 파일 | 내용 |
|---|---|
| `SKILL.md` | 실행 절차 |
| `process.md` | 방법론: 단계별 기준, 질문·리뷰·커밋 규칙, 프로젝트 문서의 역할 |
| `templates/` | 단계별 문서 템플릿. SPEC은 접두사별 |
| `tracker-github.md` | GitHub Project 이슈 연동(선택)과 PR 생성 |

<br>

## 스택 추가

공통 파일은 그대로 두고 두 가지만 만든다.

- `stacks/<stack>.md`: 코드 규칙과 "스택 연결 값"(`process.md`의 표를 채운다)
- `skills/sdd-init-<stack>/`: 프로젝트 세팅 스킬. 없으면 프레임워크의 생성 도구로 대신한다
