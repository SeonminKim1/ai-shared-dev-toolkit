# ai-shared-dev-toolkit

**SDD(Spec-Driven Development) 기반의 1인 풀스택 개발 툴킷.** (Claude Code)

코드보다 명세(spec)를 먼저 확정하고, 확정한 명세를 기준으로 구현하고 검증한다.

- **명세가 기준**: 명세에 없는 동작은 추측해서 구현하지 않고, 명세를 먼저 수정한다.
- **전 과정 지원**: 기획, 디자인, 프로젝트 세팅, 기능 개발, 문서 정리를 `sdd-*` 명령으로 진행한다.
- **기록 유지**: 기능마다 요구사항부터 구현 결과까지 `docs/`에 남는다.

프로젝트에 `.claude` 서브모듈로 추가해 사용한다.

```sh
git submodule add https://github.com/SeonminKim1/ai-shared-dev-toolkit.git .claude
```

- 명령과 권한 설정은 추가하면 바로 적용된다.
- 자동 업데이트만 별도 등록이 필요하다. [hooks](hooks/README.md)를 참고한다.
- 이미 적용된 프로젝트는 `git clone --recurse-submodules <저장소>`로 받는다.

<br>

## 🧭 개발 흐름

<img src="docs/sdd-flow.svg" alt="SDD 개발 흐름: 프로젝트 세팅만 1회, 기능과 문서 정리는 반복, 계획이나 디자인이 바뀌면 기획과 디자인을 다시 진행" width="100%">

| 단계 | 명령 | 역할 | 시점 |
|---|---|---|---|
| 1. 기획 | `/sdd-idea <메모>` | 아이디어를 로드맵과 요구사항으로 구체화 | 시작할 때, 계획이 바뀔 때 |
| 2. 디자인 | `/sdd-design` | 시안 비교 후 디자인 기준 확정 | 시작할 때, 디자인이 바뀔 때 |
| 3. 프로젝트 세팅 | `/sdd-init-fastapi`<br>`/sdd-init-react` | 기본 구조와 `CLAUDE.md` 생성 | 시작할 때 1회 |
| 4. 기능 | `/sdd-feat <설명>` | 명세 → 구현 → 리뷰 → PR | 기능마다 |
| 5. 문서 정리 | `/sdd-docs` | 문서를 코드와 일치시키고 로드맵 재검토 | 마일스톤마다 |

**마일스톤**은 로드맵에서 기능을 묶은 단위로, 완료하면 직접 사용해 볼 수 있는 결과가 나온다.

아키텍처 다이어그램은 `/sdd-docs`가 [`arch-diagram`](skills/arch-diagram/README.md)으로 생성하고 갱신한다. 다이어그램만 필요하면 `/arch-diagram <그릴 내용>`을 직접 실행한다.

**화면이 없는 백엔드 프로젝트**는 2단계(디자인)를 생략한다.

### 지속적인 추가와 수정

제품은 한 번에 완성하지 않고 마일스톤을 이어 가며 계속 추가하고 수정한다. 로드맵도 그에 맞춰 바뀐다.

| 상황 | 방법 |
|---|---|
| 현재 기능과 무관한 추가 | 로드맵의 다음 마일스톤에 추가하고, 하던 개발을 계속 |
| 현재 기능의 동작 변경 | 명세를 먼저 수정하고 이어서 구현 |
| 완료한 기능 수정 | `/sdd-feat <기능 이름> <변경 내용>` |
| 우선순위, 범위, 방향 변경 | `/sdd-idea <변경 내용>`으로 로드맵 조정 |
| 디자인 변경 | `/sdd-design <변경 내용>` |

<br>

## 🔨 기능 개발 (SDD 5단계)

PRD → SPEC → PLAN → TASK → IMPLEMENT 순서로 진행한다.

```sh
/sdd-feat                                  # 로드맵의 다음 기능
/sdd-feat 사용자가 주문을 생성한다.        # 새 기능
/sdd-feat api-order-create 쿠폰 필드 추가   # 기존 기능 수정
```

| 단계 | 내용 | 독립 리뷰 |
|---|---|---|
| PRD, SPEC | 요구사항과 동작 정의 | SPEC 작성 후 |
| PLAN, TASK | 변경 범위와 작업 순서 설계 | TASK 작성 후 |
| IMPLEMENT | 작업 단위로 구현, 테스트, 커밋 | 위험도가 높은 작업만 |
| 완료 | `/code-review` 후 PR 생성 | |

- 단계와 작업이 끝날 때마다 사용자 확인을 거친다.
- 버그와 문구 수정은 명세 단계를 생략하고 바로 구현한다.
- 머지는 사용자가 직접 한다.

상세 절차와 스택 추가 방법은 [sdd-feat](skills/sdd-feat/README.md)에 있다.

<br>

## 📦 외부 스킬

검증된 외부 스킬을 `vendor/`에서 관리하고, 정해진 시점에 필요한 부분만 참조한다.

| 명령 | 참조 시점 | 외부 스킬 | 정의 위치 |
|---|---|---|---|
| `/sdd-idea` | 요구사항 질문 | [grilling](https://github.com/mattpocock/skills) | [sdd-idea](skills/sdd-idea/SKILL.md) |
| `/sdd-design` | 시안 제작 전 | [frontend-design](https://github.com/anthropics/skills) | [sdd-design](skills/sdd-design/SKILL.md) |
| `/sdd-feat` | PostgreSQL 모델 설계 | [supabase-postgres-best-practices](https://github.com/supabase/agent-skills) | [fastapi.md](stacks/fastapi.md) |
| `/sdd-feat` | MongoDB 모델 설계 | [mongodb-schema-design](https://github.com/mongodb/agent-skills) | [fastapi.md](stacks/fastapi.md) |
| `/sdd-feat` | 테스트 작성 전 | [tdd](https://github.com/mattpocock/skills) | [process.md](skills/sdd-feat/process.md) |
| `/sdd-feat` | React 화면 최종 점검 | [web-design-guidelines](https://github.com/vercel-labs/agent-skills) | [react.md](stacks/react.md) |

규칙이 충돌하면 `CLAUDE.md` → 툴킷 규칙 → 외부 스킬 순으로 우선한다.

<br>

## 🗂️ 구조

**이 저장소**

```
ai-shared-dev-toolkit/
├── skills/                   스킬 (명령)
│   ├── sdd-idea/             1. 기획
│   ├── sdd-design/           2. 디자인
│   ├── sdd-init-fastapi/     3. 프로젝트 세팅 (백엔드)
│   ├── sdd-init-react/       3. 프로젝트 세팅 (프론트엔드)
│   ├── sdd-feat/             4. 기능
│   ├── sdd-docs/             5. 문서 정리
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

<br>

## 🔄 업데이트

```sh
git submodule update --remote .claude
```

업데이트 후 변경된 `.claude`를 커밋한다.

<br>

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

<br>

---

학습·글쓰기 스킬은 [ai-shared-study-toolkit](https://github.com/SeonminKim1/ai-shared-study-toolkit)에 있다.
