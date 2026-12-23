# ai-shared-dev-toolkit

1인 풀스택 개발에 쓰는 AI 자산 모음. 어느 저장소든 .claude 서브모듈로 붙여 쓴다. (Claude Code)

```sh
git submodule add https://github.com/SeonminKim1/ai-shared-dev-toolkit.git .claude
```

| 명령 | 하는 일 |
|---|---|
| [`/sdd-idea <메모>`](#-개발-흐름) | 아이디어 메모를 로드맵과 요구사항으로 정리 |
| [`/sdd-init-fastapi`](#-개발-흐름) | 새 FastAPI 프로젝트 뼈대 생성 (첫 기능 전에 1회) |
| [`/sdd-init-react`](#-개발-흐름) | 새 React(Vite) 프로젝트 뼈대 생성 (첫 기능 전에 1회) |
| [`/sdd-design`](#-개발-흐름) | 화면 시안을 비교해 디자인 기준 결정 (첫 화면 전에 1회) |
| [`/sdd-feat <기능 설명>`](#-개발-흐름) | SDD 5단계로 기능 추가·수정 (명령 하나로 진행) |
| [`/sdd-docs`](#-개발-흐름) | 문서를 코드와 맞추고 겹친 내용 정리 (단계가 끝날 때) |
| [`/arch-diagram <그릴 내용>`](#-arch-diagram) | 기술 로고가 들어간 아키텍처 그림을 README용 SVG로 생성 |

<br>

## 🧭 개발 흐름

문서(spec)를 먼저 정하고 코드를 쓰는 SDD(Spec-Driven Development) 방식이다. 1~3은 프로젝트에 한 번, 4는 기능마다, 5는 로드맵의 한 단계가 끝날 때마다 한다. `sdd-`가 붙은 명령은 이 순서에 들어가고, 붙지 않은 `/arch-diagram`은 아무 때나 따로 쓴다.

| 순서 | 명령 | 남는 것 | 나중에 바꿀 때 |
|---|---|---|---|
| 1. 기획 | `/sdd-idea <메모>` | `docs/roadmap.md`, `CLAUDE.md` 요구사항 | `/sdd-idea <바꿀 점>` |
| 2. 뼈대 | `/sdd-init-fastapi backend`, `/sdd-init-react console` | 기본 코드, `README.md`, `CLAUDE.md` | 다시 돌리지 않고 직접 고친다 |
| 3. 디자인 | `/sdd-design` | `docs/ui-design.md` | `/sdd-design <바꿀 점>` |
| 4. 기능 | `/sdd-feat <시작 문장>` → `/code-review` → PR | 코드, `docs/NNN-<기능>/`, 로드맵 체크 | `/sdd-feat <기능 이름> <바꿀 점>` |
| 5. 문서 정리 | `/sdd-docs` | 코드와 맞춘 README·로드맵, 구조 그림 | 문서가 어긋날 때 다시 |

화면이 없으면 3을 건너뛴다. 1~3은 끝날 때마다 확인받고 `main`에 커밋한다. 4는 기능마다 브랜치와 PR을 만들고, 머지는 직접 한다.

### 기능 하나의 진행 (`/sdd-feat`)

| 단계 | 하는 일 | 독립 리뷰 |
|---|---|---|
| PRD → SPEC | 무엇을, 어떻게 동작하게 할지 | SPEC 뒤 |
| PLAN → TASK | 어떤 파일을, 어떤 순서로 바꿀지 | TASK 뒤 |
| IMPLEMENT | 작업 하나씩 구현, 테스트, 커밋 | 위험한 작업만(최대 2개) |
| 마무리 | README·로드맵 갱신 → `/code-review` → PR | |

단계와 작업이 하나 끝날 때마다 멈추고 확인받는다. 작은 기능은 문서 리뷰를 한 번으로 줄이고, 버그·문구 수정은 바로 구현한다.

```sh
/sdd-feat                                       # 로드맵의 다음 기능
/sdd-feat 유저가 주문을 생성한다.               # 새 기능 → docs/001-api-order-create/
/sdd-feat api-order-create 쿠폰 필드 추가        # 기존 기능 수정
```

문서마다 맡은 내용은 [process.md](skills/sdd-feat/process.md)의 "프로젝트 문서"에 있다. 단계마다 읽는 외부 스킬은 [외부 스킬](#-외부-스킬-vendor) 표에 있다.

지원 스택은 **FastAPI**(init 스킬 포함), **Spring Boot**(규칙 초안), **React**(프론트엔드, init 스킬 포함)이며, 스택 규칙은 `stacks/`에 있다.

- 단계별 설명 · 파일 구성 · 다른 언어 추가 → [skills/sdd-feat/README.md](skills/sdd-feat/README.md)

<br>

## 🗂️ 구조

**이 저장소** (프로젝트에는 `.claude/`로 붙는다)

```
skills/          명령. sdd-*는 개발 흐름의 단계, arch-diagram은 따로 쓰는 도구
stacks/          스택별 코드 규칙 (각 프로젝트 CLAUDE.md가 import)
vendor/          외부 스킬 원본 (수정 금지, scripts/sync-vendor.sh로 갱신)
hooks/           공용 훅 (~/.claude/settings.json에 등록)
scripts/         이 저장소를 관리하는 스크립트
settings.json    권한만 (uv·gradlew·gh 허용, 위험 명령 차단). 개인용
```

**이 툴킷을 쓰는 프로젝트** (백엔드와 화면이 함께 있을 때)

```
.claude/              이 저장소 (서브모듈)
CLAUDE.md             여러 기능이 지킬 규칙
README.md             소개, 실행 방법, API·화면 표
docs/
  roadmap.md          목표, 범위, 기능 순서, 진행 상황
  ui-design.md        디자인 기준
  001-<기능>/         prd, spec, plan, task, implement
backend/              FastAPI. CLAUDE.md가 stacks/fastapi.md를 import
console/              React. CLAUDE.md가 stacks/react.md를 import
```

`docs/deploy.md`, `docs/architecture/` 같은 문서는 필요해질 때만 만든다.

<br>

## 📚 arch-diagram

아키텍처·배포 구조 그림을 JSON 원본에서 기술 로고가 들어간 SVG로 만든다. 시퀀스·ERD 같은 그림은 로고 없이 만든다.

```
/arch-diagram <그릴 내용 또는 고칠 그림 경로>
```

필요한 프로그램 · 스크립트 직접 쓰기 · 예시 그림은 [skills/arch-diagram/README.md](skills/arch-diagram/README.md) 참고

<br>

## 📦 외부 스킬 (vendor)

검증된 외부 스킬의 원본. 명령으로 부르지 않는다. SDD 스킬이 아래 단계에서 필요한 부분만 읽는다.

| 단계 | 읽는 때 | 외부 스킬 | 쓰는 부분 | 연결된 곳 |
|---|---|---|---|---|
| 1. 기획 `/sdd-idea` | 질문할 때 | `grilling` | 묶어서 묻기, 추천 답 주기 | [sdd-idea](skills/sdd-idea/SKILL.md) |
| 3. 디자인 `/sdd-design` | 시안을 만들기 전 | `frontend-design` | 전체 | [sdd-design](skills/sdd-design/SKILL.md) |
| 4. 기능 `/sdd-feat` | 모델·DB 설계 (FastAPI + PostgreSQL) | `supabase-postgres-best-practices` | 필요한 규칙 파일만 | [fastapi.md](stacks/fastapi.md) |
| 4. 기능 `/sdd-feat` | 모델·DB 설계 (FastAPI + MongoDB) | `mongodb-schema-design` | 필요한 규칙 파일, 포함·참조 판단 기준 | [fastapi.md](stacks/fastapi.md) |
| 4. 기능 `/sdd-feat` | 테스트를 쓰기 전 | `tdd` | 좋은 테스트의 기준, 피할 방식 | [process.md](skills/sdd-feat/process.md) |
| 4. 기능 `/sdd-feat` | 화면 완료 점검 (React) | `web-design-guidelines` | 점검 목록 | [react.md](stacks/react.md) |

- 2. 뼈대(`/sdd-init-*`)와 5. 문서 정리(`/sdd-docs`)는 외부 스킬을 읽지 않는다.
- 내용이 부딪히면 `CLAUDE.md` → 우리 스킬·스택 파일 → 외부 스킬 순으로 따른다.
- 읽는 때를 바꾸려면 "연결된 곳"을 고치고 이 표도 맞춘다.
- 출처: [anthropics/skills](https://github.com/anthropics/skills)(`frontend-design`), [mattpocock/skills](https://github.com/mattpocock/skills)(`grilling`, `tdd`), [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills)(`web-design-guidelines`), [supabase/agent-skills](https://github.com/supabase/agent-skills), [mongodb/agent-skills](https://github.com/mongodb/agent-skills). 고정한 커밋과 라이선스는 [vendor.json](vendor/vendor.json)에 있다.

업데이트는 이 저장소에서 한다. `main`에 머지하면 각 프로젝트로 퍼지므로 내용을 확인하고 PR로 올린다.

```sh
scripts/sync-vendor.sh                 # 바뀐 내용과 크기 보기
scripts/sync-vendor.sh --apply tdd     # 확인한 스킬만 반영
scripts/sync-vendor.sh --verify        # 원본 그대로인지 확인
```

<br>

학습·글쓰기 스킬(`/learning-examples`, `/tistory-post`)은 [ai-shared-study-toolkit](https://github.com/SeonminKim1/ai-shared-study-toolkit)으로 옮겼다.

<br>

## 🔄 업데이트

```sh
git submodule update --remote .claude
```

갱신 후 `.claude/`가 modified로 보이는 건 서브모듈이 가리키는 커밋이 바뀐 것이라 정상<br>
서브모듈이 있는 프로젝트를 처음 clone할 때는 `git clone --recurse-submodules`를 사용

Claude를 켤 때 자동으로 갱신하려면 [hooks/README.md](hooks/README.md)를 참고한다.

<br>

## 🤝 기여

다른 프로젝트에서 쓰다가 고칠 게 생기면 그 자리에서 바로 PR을 보낸다.

```sh
cd .claude
git switch -c improve/<내용>   # 브랜치 먼저 (안 하면 커밋 유실 위험)
git commit -am "<설명>" && git push -u origin HEAD && gh pr create
```

머지한 뒤에는 `.claude`에서 `git switch main`으로 돌아온다. 다른 브랜치에 있으면 자동 갱신이 멈춘다.

폴더별 작성 규칙은 [CONTRIBUTING.md](CONTRIBUTING.md) 참고
