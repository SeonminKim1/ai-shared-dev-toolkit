# SDD 활용 정리

명세(spec)를 먼저 정하고 코드를 쓰는 SDD 스킬을 이 툴킷에서 어떻게 만들고 다듬었는지 요약.

<br>

## 목적: 결과를 빠르게
- 방법론만으로는 느리다. 기존에 쌓은 규칙·코드를 SDD에 녹여 매번 다시 정하지 않게 함
- 녹인 것: 레이어 구조·DI·에러 처리·테스트 규칙(`stacks/`), 기본 코드(`sdd-init-*/files/`)
- 새 프로젝트는 init 한 번으로 기본 구조·규칙·`CLAUDE.md`까지 끝, 디자인 기준만 정하면 첫 기능 시작
- spec·plan 단계는 규칙을 그대로 참조하니 질문·결정이 줄어듦
- 파일럿에서 나온 문제는 규칙 문서로 되돌려 다음 프로젝트가 같은 실수를 안 함

```
/sdd-idea → /sdd-init-<스택> → /sdd-design → /sdd-feat → /sdd-docs
스택 규칙(stacks/<스택>.md)은 init과 sdd-feat이 함께 쓴다
```

<br>

## sdd (공통 기반: init + stacks)
- `/sdd-init-fastapi`, `/sdd-init-react`: 새 프로젝트 기본 구조·`CLAUDE.md`·README 생성 (1회)
- 대상 폴더 인자(`/sdd-init-<스택> [폴더]`)로 모노레포 하위 폴더도 지원. `.claude/`·기능 문서·README는 루트에 하나
- 루트 `CLAUDE.md`·문서에 이미 정해진 값은 다시 묻지 않음
- `stacks/*.md`: 스택 규칙 + "스택 연결 값"(에러 표, 변경 파일, 확인 명령 등)
- FastAPI → Spring Boot(초안) → React 순으로 확장
- 공통 문서는 스택 중립으로 정리. 스택별 표현은 연결 값으로 뺌
- 대원칙: 모든 문서는 간결하게 핵심만. 기호로 압축하지 않고 소제목·표·짧은 문장으로 나눔

<br>

## sdd-feat (11-05)
- 자체 5단계: PRD → SPEC → PLAN → TASK → IMPLEMENT, 문서는 `docs/NNN-<feature>/`
- `/sdd-feat` 하나로 진행. 단계마다 문서 확인 후 다음
- 작은 변경은 단계 축소 (버그·문구는 바로 IMPLEMENT)
- GitHub Project 연동(`tracker-github.md`)
- 기능 폴더 번호(12-09): 3자리 순번. 브랜치·커밋·명령 인자는 번호 없는 이름
- 독립 리뷰(12-10): 단계 문서와 작업 하나가 끝날 때마다, 보여주기 전에 맥락 없는 서브에이전트가 리뷰. 작성자 시점의 빈틈을 잡기 위함
- 리뷰 토큰 절약(12-17): 읽을 범위를 관련 절·바뀐 파일로 좁히고, 작은 기능은 문서 리뷰를 TASK 뒤 한 번으로
- 독립 리뷰 축소(12-23): API 기능 하나에 9번이던 것을 SPEC 뒤, TASK 뒤, 위험한 작업(최대 2개)으로 줄임. 작업마다 멈추는 확인은 학습 목적이라 유지

<br>

## 정리한 것 (12-23)
- spec-kit 기반 `sdd-speckit`과 `gstack` 메모 삭제: `sdd-feat`과 역할이 겹치고 잘 쓰지 않음. 필요하면 git 기록에서 찾는다
- `learning-examples`·`tistory-post`는 ai-shared-study-toolkit으로 이전

<br>

## 기획·디자인·프로젝트 문서 (12-23)
- `/sdd-idea`: 메모 → `docs/roadmap.md`(목표, 범위, 순서). 로드맵의 "시작 문장"을 `/sdd-feat`에 그대로 넘긴다
- `/sdd-design`: 시안 비교 → `docs/ui-design.md`. 화면을 만든 뒤 디자인을 다시 맞추는 일을 줄이기 위함
- `/sdd-docs`: 마일스톤이 끝날 때 문서를 코드와 맞추고 겹침을 줄임. 아키텍처 다이어그램은 `arch-diagram`을 불러 갱신
- 프로젝트 문서는 `CLAUDE.md`·README·로드맵·디자인 기준 네 개가 기본. 나머지는 필요할 때만 만들어 역할이 겹치지 않게 함
- 외부 스킬은 `vendor/`에 원본만 두고 정한 시점에만 읽음
- 단계 사이의 빈틈 보완: 단계마다 커밋, PostgreSQL은 Alembic, 화면과 API는 Vite 프록시, 마일스톤 끝에 실제 화면·API·DB 확인
- 계획 조정: 다음 마일스톤만 자세히 정하고, 개발 도중과 마일스톤 끝에 로드맵을 고침. 처음에 다 정하고 순서대로 만드는 방식이 되지 않게 하기 위함
- 작은 기능의 문서 확인을 4번에서 2번으로 줄임
