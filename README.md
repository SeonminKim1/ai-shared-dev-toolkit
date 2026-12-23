# ai-shared-dev-toolkit

혼자서 기획부터 백엔드, 화면까지 개발할 때 쓰는 Claude Code 스킬 모음.

프로젝트에 `.claude` 서브모듈로 붙여 쓴다.

```sh
git submodule add https://github.com/SeonminKim1/ai-shared-dev-toolkit.git .claude
```

<br>

## 🧭 개발 흐름

문서로 먼저 정하고 코드를 쓴다.

```mermaid
flowchart LR
    subgraph once["처음 한 번"]
        direction LR
        idea["<b>1. 기획</b><br>/sdd-idea"] --> init["<b>2. 뼈대</b><br>/sdd-init-*"] --> design["<b>3. 디자인</b><br>/sdd-design"]
    end
    subgraph loop["반복"]
        direction LR
        feat["<b>4. 기능</b><br>/sdd-feat"] -->|로드맵 한 단계 끝| docs["<b>5. 문서 정리</b><br>/sdd-docs"]
        feat -->|다음 기능| feat
        docs -->|다음 단계| feat
    end
    once --> loop
```

| 순서 | 명령 | 하는 일 | 언제 |
|---|---|---|---|
| 1. 기획 | `/sdd-idea <메모>` | 메모를 로드맵과 요구사항으로 정리 | 처음 한 번 |
| 2. 뼈대 | `/sdd-init-fastapi`<br>`/sdd-init-react` | 기본 코드, README, `CLAUDE.md` 생성 | 처음 한 번 |
| 3. 디자인 | `/sdd-design` | 시안을 비교해 디자인 기준 결정 | 첫 화면 전 |
| 4. 기능 | `/sdd-feat <설명>` | 문서 → 구현 → 리뷰 → PR | 기능마다 |
| 5. 문서 정리 | `/sdd-docs` | 문서를 코드와 맞춤 | 로드맵 한 단계가 끝날 때 |

구조 그림이 필요하면 언제든 [`/arch-diagram <그릴 내용>`](skills/arch-diagram/README.md)을 쓴다.

**나중에 바꿀 때**는 같은 명령에 바꿀 점을 적는다. 뼈대만 다시 돌리지 않고 직접 고친다.

<br>

## 🔨 기능 하나 만들기

```sh
/sdd-feat                                  # 로드맵의 다음 기능
/sdd-feat 유저가 주문을 생성한다.          # 새 기능
/sdd-feat api-order-create 쿠폰 필드 추가   # 기존 기능 수정
```

| 단계 | 정하는 것 | 독립 리뷰 |
|---|---|---|
| PRD → SPEC | 무엇을, 어떻게 동작하게 할지 | SPEC 뒤 |
| PLAN → TASK | 어떤 파일을, 어떤 순서로 바꿀지 | TASK 뒤 |
| IMPLEMENT | 작업 하나씩 구현하고 테스트 | 위험한 작업만 |
| 마무리 | `/code-review` 후 PR | |

- 단계와 작업이 끝날 때마다 멈추고 확인받는다.
- 버그와 문구 수정은 바로 구현한다.
- 머지는 직접 한다.

자세한 설명과 다른 언어 추가 방법은 [sdd-feat](skills/sdd-feat/README.md)에 있다.

<br>

## 📦 외부 스킬

검증된 외부 스킬을 `vendor/`에 모아 두고, 아래 때에만 필요한 부분을 읽는다.

| 명령 | 읽는 때 | 외부 스킬 | 연결된 곳 |
|---|---|---|---|
| `/sdd-idea` | 질문할 때 | [grilling](https://github.com/mattpocock/skills) | [sdd-idea](skills/sdd-idea/SKILL.md) |
| `/sdd-design` | 시안을 만들기 전 | [frontend-design](https://github.com/anthropics/skills) | [sdd-design](skills/sdd-design/SKILL.md) |
| `/sdd-feat` | PostgreSQL 설계 | [supabase-postgres-best-practices](https://github.com/supabase/agent-skills) | [fastapi.md](stacks/fastapi.md) |
| `/sdd-feat` | MongoDB 설계 | [mongodb-schema-design](https://github.com/mongodb/agent-skills) | [fastapi.md](stacks/fastapi.md) |
| `/sdd-feat` | 테스트를 쓰기 전 | [tdd](https://github.com/mattpocock/skills) | [process.md](skills/sdd-feat/process.md) |
| `/sdd-feat` | React 화면 완료 점검 | [web-design-guidelines](https://github.com/vercel-labs/agent-skills) | [react.md](stacks/react.md) |

내용이 부딪히면 `CLAUDE.md` → 우리 규칙 → 외부 스킬 순으로 따른다.

<br>

## 🗂️ 구조

**이 저장소**

```
skills/     명령
stacks/     스택별 코드 규칙 (FastAPI, React, Spring Boot 초안)
vendor/     외부 스킬 원본
hooks/      자동 업데이트
scripts/    외부 스킬 업데이트
```

**붙여 쓰는 프로젝트**

```
.claude/            이 저장소
CLAUDE.md           여러 기능이 지킬 규칙
README.md           소개, 실행 방법, API·화면 표
docs/
  roadmap.md        목표, 범위, 순서, 진행 상황
  ui-design.md      디자인 기준
  001-<기능>/       기능별 문서
backend/            FastAPI
console/            React
```

<br>

## 🔄 업데이트

```sh
git submodule update --remote .claude
```

`.claude`가 수정됨으로 보이면 함께 커밋한다. 자동으로 받으려면 [hooks](hooks/README.md)를 등록한다.

<br>

## 🤝 고칠 때

프로젝트 안의 `.claude`에서 바로 고쳐 PR을 보낸다.

```sh
cd .claude
git switch -c improve/<내용>
git commit -am "<설명>"
git push -u origin HEAD && gh pr create
```

머지한 뒤에는 `git switch main`으로 돌아온다. 다른 브랜치에 있으면 자동 업데이트가 멈춘다.

작성 규칙과 외부 스킬 업데이트 방법은 [CONTRIBUTING.md](CONTRIBUTING.md)에 있다.

<br>

---

학습·글쓰기 스킬은 [ai-shared-study-toolkit](https://github.com/SeonminKim1/ai-shared-study-toolkit)에 있다.
