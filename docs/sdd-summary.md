# SDD 활용 정리

문서(spec)를 먼저 정하고 코드를 쓰는 SDD 스킬을 이 툴킷에서 어떻게 만들고 다듬었는지 요약.

<br>

## 목적: 결과를 빠르게
- 방법론만으로는 느리다. 기존에 쌓은 규칙·코드를 SDD에 녹여 매번 다시 정하지 않게 함
- 녹인 것: 레이어 구조·DI·에러 처리·테스트 규칙(`stacks/`), 기본 코드(`sdd-init-*/files/`)
- 새 프로젝트는 init 한 번으로 뼈대·규칙·`CLAUDE.md`까지 끝, 바로 첫 기능 시작
- spec·plan 단계는 규칙을 그대로 참조하니 질문·결정이 줄어듦
- 파일럿에서 나온 문제는 규칙 문서로 되돌려 다음 프로젝트가 같은 실수를 안 함

```
/sdd-init-<스택>  ──(방식 선택)──▶  sdd-feat   또는   sdd-speckit
        └──────────── stacks/<스택>.md (두 방식이 같이 씀) ────────────┘
```

<br>

## sdd (공통 기반: init + stacks)
- `/sdd-init-fastapi`, `/sdd-init-react`: 새 프로젝트 뼈대·`CLAUDE.md`·README 생성, SDD 방식 선택 (1회)
- 대상 폴더 인자(`/sdd-init-<스택> [폴더]`)로 모노레포 하위 폴더도 지원. `.claude/`·기능 문서·README는 루트에 하나
- 루트 `CLAUDE.md`·문서에 이미 정해진 값은 다시 묻지 않음
- `stacks/*.md`: 스택 규칙 + "스택 연결 값"(에러 표, 변경 파일, 확인 명령 등)
- FastAPI → Spring Boot(초안) → React 순으로 확장
- 공통 문서는 스택 중립으로 정리. 스택별 표현은 연결 값으로 뺌
- 대원칙: 모든 문서는 간결하게 핵심만. 기호로 압축하지 않고 소제목·표·짧은 문장으로 나눔 (두 방식 모두)

<br>

## sdd-feat (11-05)
- 자체 5단계: PRD → SPEC → PLAN → TASK → IMPLEMENT, 문서는 `docs/NNN-<feature>/`
- `/sdd-feat` 하나로 진행. 단계마다 문서 확인 후 다음
- 작은 변경은 단계 축소 (버그·문구는 바로 IMPLEMENT)
- GitHub Project 연동(`tracker-github.md`). speckit도 재사용
- 기능 폴더 번호(12-09): speckit처럼 3자리 순번. 브랜치·커밋·명령 인자는 번호 없는 이름
- 독립 리뷰(12-10): 단계 문서와 작업 하나가 끝날 때마다, 보여주기 전에 맥락 없는 서브에이전트가 리뷰. 작성자 시점의 빈틈을 잡기 위함
- 리뷰 토큰 절약(12-17): 읽을 범위를 관련 절·바뀐 파일로 좁히고, 작은 기능은 문서 리뷰를 TASK 뒤 한 번으로

<br>

## sdd-speckit (11-06)
- GitHub spec-kit v1.3.0 단계·산출물을 CLI 없이 한국어로 재작성, 문서는 `specs/NNN-*/`
- 7단계: specify → clarify → plan → tasks → analyze → implement ↔ converge
- 파일럿 결과 반영: 작업 변경 규칙, converge 실행 순서, API 요청 문서 점검
- 파일럿에서 찾은 문제로 `stacks/fastapi.md`(엔드포인트별 에러 문서)도 고침

<br>

## 서로의 연결
- 한 프로젝트엔 하나만. 문서 위치로 구분 (`docs/` → feat, `specs/` → speckit)
- 공유 자산: `stacks/`, `tracker-github.md`, Grill 질문 규칙, 기능 접두사(`api-`·`ui-`·`component-`·`domain-`)
- feat 문서 → speckit 옮기기 대응표 있음 (`prd.md` → `spec.md`의 `## 개요` 등)
- 둘 다 사용자 호출 전용(`disable-model-invocation`). 자동 실행 안 됨
- 정리한 내용은 `/tistory-post`로 블로그 글(#430)까지 작성
