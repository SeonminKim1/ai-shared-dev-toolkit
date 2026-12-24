# ai-shared-dev-toolkit

**SDD(Spec-Driven Development) 기반의 1인 풀스택 개발 툴킷.** (Claude Code)

코드보다 명세(spec)를 먼저 확정하고, 확정한 명세를 기준으로 구현하고 검증한다.

- **명세가 기준**: 명세에 없는 동작은 추측해서 구현하지 않고, 명세를 먼저 수정한다.
- **전 과정 지원**: 기획, 디자인, 기능 개발, 마일스톤 마무리를 `sdd-*` 명령으로 진행한다.
- **기록 유지**: 기능마다 요구사항부터 구현 결과까지 `docs/`에 남는다.

프로젝트에 `.claude` 서브모듈로 추가해 사용한다.

```sh
git submodule add https://github.com/SeonminKim1/ai-shared-dev-toolkit.git .claude
```

- 명령과 권한 설정은 추가하면 바로 적용된다.
- 자동 업데이트만 별도 등록이 필요하다. [hooks](hooks/README.md)를 참고한다.
- 이미 적용된 프로젝트는 `git clone --recurse-submodules <저장소>`로 받는다.

---

## 🧭 개발 프로세스

### 전체 흐름

<img src="docs/sdd-flow.svg" alt="SDD 개발 프로세스: 기획, 디자인, 기능 개발, 마일스톤 마무리를 마일스톤마다 반복하고, 기능 개발은 PRD부터 PR까지를 기능마다 반복한다. 단계별 핵심 문서와 외부 스킬을 함께 표시한다. 프로젝트 세팅은 첫 기능 개발 전에 1회" width="100%">

### 단계별 명령과 결과물

| 단계 | 하는 일 | 결과물 | 외부 스킬 |
|---|---|---|---|
| **1. 기획**<br>`/sdd-idea <아이디어>` | 아이디어를 로드맵과<br>요구사항으로 구체화 | `docs/roadmap.md`<br>`CLAUDE.md` | [grilling](https://github.com/mattpocock/skills)<br>요구사항의 빈틈을 묻는 질문 방식 |
| **2. 디자인**<br>`/sdd-design` | 시안을 비교해<br>디자인 시스템의 기준 확정 | `docs/ui-design.md` | [frontend-design](https://github.com/anthropics/skills)<br>개성 있는 화면 시안을 만드는 기준 |
| **3. 기능 개발**<br>`/sdd-feat <설명>` | 명세를 확정하고 구현 | `docs/NNN-<feature>/`<br>코드, PR | [기능 개발 단계](#기능-개발-단계) 참고 |
| **4. 마일스톤 마무리**<br>`/sdd-docs` | 빠뜨린 문서를 고치고<br>로드맵 재검토 | `docs/roadmap.md`<br>정리된 문서 | |

- **프로젝트 세팅**: 첫 기능 개발 전에 `/sdd-init-fastapi`, `/sdd-init-react`로 기본 구조와 `CLAUDE.md`를 만든다.
- **마일스톤**: 함께 완성할 기능의 묶음. 완료하면 직접 사용해 볼 수 있는 결과가 나온다.
- **계획 변경**: 새로 떠오른 기능은 로드맵의 다음 마일스톤에 넣는다. 우선순위나 방향이 바뀌면 `/sdd-idea`를 다시 실행한다.
- **디자인**: `/sdd-design`은 색, 글꼴, 공통 컴포넌트의 기준을 문서로 정한다. 화면이 없거나 디자인이 바뀌지 않으면 생략한다.
- **디자인 시스템**: 정한 기준을 공통 코드로 만드는 작업. 로드맵에 자동으로 들어가므로 `/sdd-feat`을 순서대로 실행하면 된다. 디자인을 바꿀 때도 같다.
- **아키텍처 다이어그램**: 구성이 바뀐 기능을 개발할 때 함께 갱신한다. 다이어그램만 필요하면 [`/arch-diagram`](skills/arch-diagram/README.md)을 직접 실행한다.

---

### 기능 개발 단계

가장 자주 반복하고, 단계마다 사용자 확인이 필요한 과정이다.

| 단계 | 정하는 것 | 독립 리뷰 | 외부 스킬 |
|---|---|---|---|
| **PRD**<br>`prd.md` | 왜, 무엇을 만드나 | | |
| **SPEC**<br>`spec.md` | 어떻게 동작하나 | PRD와 SPEC | [supabase-postgres-best-practices](https://github.com/supabase/agent-skills)<br>PostgreSQL 테이블, 인덱스, 쿼리 설계 규칙<br>[mongodb-schema-design](https://github.com/mongodb/agent-skills)<br>MongoDB 문서 구조 설계 규칙 |
| **PLAN**<br>`plan.md` | 코드 어디를 바꾸나 | | SPEC과 같음 (데이터 변경이 있을 때) |
| **TASK**<br>`task.md` | 어떤 순서로 하나 | PLAN과 TASK | |
| **IMPLEMENT**<br>코드, `implement.md` | 제대로 동작하나 | 위험도가<br>높은 작업만 | [tdd](https://github.com/mattpocock/skills)<br>좋은 테스트의 기준과 피할 패턴<br>[web-design-guidelines](https://github.com/vercel-labs/agent-skills)<br>React 화면의 접근성, 사용성 최종 점검 |
| **PR** | 머지해도 되나 | `/code-review` | |

- **명령**: `/sdd-feat`만 입력하면 로드맵의 다음 기능을 시작한다. 로드맵에 없는 기능은 `/sdd-feat <설명>`, 기존 기능 수정은 `/sdd-feat <기능 이름> <변경 내용>`으로 한다.
- **버그, 문구 수정**: 명세가 바뀌지 않으면 바로 구현한다. 동작이 달라지면 SPEC부터 시작한다.
- **문서 갱신**: 코드가 바뀌어 틀려진 문서는 같은 PR에서 고친다. 마일스톤 마무리에서는 빠뜨린 것과 겹친 내용만 정리한다.
- **PR 머지**: 사용자가 직접 한다.
- **더 보기**: [sdd-feat](skills/sdd-feat/README.md)에서 변경 크기별 절차, 개발 중 변경, 스택 추가 방법을 설명한다.

### 외부 스킬 관리

- 원본은 `vendor/`에 있고, 각 단계가 필요한 부분만 자동으로 참조한다. 직접 실행할 필요는 없다.
- DB와 화면 스킬은 해당 스택을 쓸 때만 참조한다. 자세한 시점은 [fastapi.md](stacks/fastapi.md), [react.md](stacks/react.md), [process.md](skills/sdd-feat/process.md)에 있다.
- 규칙이 충돌하면 `CLAUDE.md` → 툴킷 규칙 → 외부 스킬 순으로 우선한다.

---

## 🗂️ 구조

**이 저장소**

```
ai-shared-dev-toolkit/
├── skills/                   스킬 (명령)
│   ├── sdd-idea/             1. 기획
│   ├── sdd-design/           2. 디자인
│   ├── sdd-init-fastapi/     프로젝트 세팅 (백엔드, 1회)
│   ├── sdd-init-react/       프로젝트 세팅 (프론트엔드, 1회)
│   ├── sdd-feat/             3. 기능 개발
│   ├── sdd-docs/             4. 마일스톤 마무리
│   └── arch-diagram/         아키텍처 다이어그램
├── stacks/                   스택별 코드 규칙
│   ├── fastapi.md            백엔드
│   ├── react.md              프론트엔드
│   └── spring-boot.md        백엔드 (초안)
├── vendor/                   외부 스킬 원본 (수정 금지)
├── hooks/                    자동 업데이트
├── scripts/                  외부 스킬 업데이트
└── settings.json             권한 설정 (개인용)
```

**적용 프로젝트**

```
my-project/
├── .claude/                  이 저장소 (서브모듈)
├── CLAUDE.md                 프로젝트 공통 규칙
├── README.md                 소개, 실행 방법, API·화면 표
├── docs/                     프로젝트 문서
│   ├── roadmap.md            목표, 범위, 마일스톤, 진행 상황
│   ├── ui-design.md          디자인 기준
│   └── 001-<feature>/        기능별 명세와 기록
│       ├── prd.md            요구사항
│       ├── spec.md           동작
│       ├── plan.md           변경 범위
│       ├── task.md           작업 순서
│       └── implement.md      구현 기록
├── backend/                  FastAPI
└── console/                  React
```

---

## 🔄 업데이트

```sh
git submodule update --remote .claude
```

업데이트 후 변경된 `.claude`를 커밋한다.

---

## 🤝 기여

사용 중인 프로젝트의 `.claude`에서 바로 수정해 PR을 보낸다.

```sh
cd .claude
git switch -c improve/<내용>
git commit -am "<설명>"
git push -u origin HEAD && gh pr create
```

머지 후 `git switch main`으로 복귀한다. 다른 브랜치에서는 자동 업데이트가 중단된다.

작성 규칙과 외부 스킬 업데이트 방법은 [CONTRIBUTING.md](CONTRIBUTING.md)에 있다.
