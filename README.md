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

| 순서 | 명령 | 남는 문서 |
|---|---|---|
| 1. 기획 | `/sdd-idea <메모>` | `docs/roadmap.md`, `CLAUDE.md` 요구사항 |
| 2. 뼈대 | `/sdd-init-fastapi backend`, `/sdd-init-react console` | `README.md`, `CLAUDE.md` |
| 3. 디자인 | `/sdd-design` | `docs/ui-design.md` |
| 4. 기능 | `/sdd-feat <시작 문장>` → `/code-review` → PR | `docs/NNN-<기능>/`, 로드맵 체크 |
| 5. 문서 정리 | `/sdd-docs` | README·로드맵을 코드와 맞춤, 구조 그림 |

```sh
/sdd-feat                                       # 로드맵의 다음 기능
/sdd-feat 유저가 주문을 생성한다.               # 새 기능 → docs/001-api-order-create/
/sdd-feat api-order-create 쿠폰 필드 추가        # 기존 기능 수정
```

문서마다 맡은 내용은 [process.md](skills/sdd-feat/process.md)의 "프로젝트 문서"에 있다.

지원 스택은 **FastAPI**(init 스킬 포함), **Spring Boot**(규칙 초안), **React**(프론트엔드, init 스킬 포함)이며, 스택 규칙은 `stacks/`에 있다.

- 단계별 설명 · 파일 구성 · 다른 언어 추가 → [skills/sdd-feat/README.md](skills/sdd-feat/README.md)

<br>

## 📚 arch-diagram

아키텍처·배포 구조 그림을 JSON 원본에서 기술 로고가 들어간 SVG로 만든다. 시퀀스·ERD 같은 그림은 로고 없이 만든다.

```
/arch-diagram <그릴 내용 또는 고칠 그림 경로>
```

필요한 프로그램 · 스크립트 직접 쓰기 · 예시 그림은 [skills/arch-diagram/README.md](skills/arch-diagram/README.md) 참고

<br>

## 📦 외부 스킬 (vendor)

검증된 외부 스킬의 원본. 명령으로 부르지 않고, SDD 스킬이 필요한 단계에서만 읽는다.

| 스킬 | 출처 | 쓰는 때 |
|---|---|---|
| `tdd` | [mattpocock/skills](https://github.com/mattpocock/skills) | `/sdd-feat` 구현에서 테스트를 쓸 때 |
| `web-design-guidelines` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | React 화면을 완료하기 전 점검 |
| `supabase-postgres-best-practices` | [supabase/agent-skills](https://github.com/supabase/agent-skills) | FastAPI + PostgreSQL의 스키마·쿼리를 정할 때 |
| `mongodb-schema-design` | [mongodb/agent-skills](https://github.com/mongodb/agent-skills) | FastAPI + MongoDB의 문서 구조를 정할 때 |
| `frontend-design` | [anthropics/skills](https://github.com/anthropics/skills) | `/sdd-design`에서 시안을 만들 때 |
| `grilling` | [mattpocock/skills](https://github.com/mattpocock/skills) | `/sdd-idea`에서 질문할 때 |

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

```
skills/<이름>/   스킬 (SKILL.md + 전용 hooks/, scripts/).
stacks/          스택별 코드 규칙 (각 프로젝트 CLAUDE.md가 import)
vendor/          외부 스킬 원본 (수정 금지, scripts/sync-vendor.sh로 갱신)
hooks/           공용 훅 (~/.claude/settings.json에 등록)
settings.json    권한만 (uv·gradlew·gh 허용, 위험 명령 차단). 개인용
```

폴더별 작성 규칙은 [CONTRIBUTING.md](CONTRIBUTING.md) 참고
