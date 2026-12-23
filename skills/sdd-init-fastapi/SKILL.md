---
name: sdd-init-fastapi
description: 빈 프로젝트에 FastAPI + Python(uv) 백엔드 뼈대와 SDD용 CLAUDE.md·README를 만든다. SDD 방식(`sdd-feat` 또는 spec-kit 기반 `sdd-speckit`)을 골라 그에 맞게 세팅한다. 새 FastAPI 프로젝트를 시작하거나 "템플릿대로 세팅해줘"라고 할 때, 첫 기능(`/sdd-feat`·`/sdd-speckit-specify`)을 시작하기 전에 사용.
---

# /sdd-init-fastapi

새 FastAPI 프로젝트를 한 번 세팅하는 절차다. 평소 코드 규칙은 `.claude/stacks/fastapi.md`, SDD 진행은 2번에서 고른 방식의 스킬이 맡는다. 아래 단계를 순서대로 **모두** 수행한다(`CLAUDE.md`만 만들고 끝내지 않는다).

**SDD 방식별 값** (아래 `<방식 …>` 자리에 넣는다)
| 항목 | `sdd-feat` | `sdd-speckit` (spec-kit 기반) |
|---|---|---|
| 스킬 폴더 | `.claude/skills/sdd-feat/` | `.claude/skills/sdd-speckit/` |
| 방법론 | `.claude/skills/sdd-feat/process.md` | `.claude/skills/sdd-speckit/process.md` |
| 첫 명령 | `/sdd-feat <기능 설명>` | `/sdd-speckit-specify <기능 설명>` |
| 기능 문서 | `docs/NNN-<feature-name>/` | `specs/NNN-<이름>/` |
| 기능 요구사항 위치 | `docs/NNN-<feature-name>/prd.md` | `specs/NNN-<이름>/spec.md`의 개요 |

**대상 폴더** (`/sdd-init-<stack> [폴더]`, 생략하면 저장소 루트): 모노레포의 하위 폴더(예: `backend`, `console`)에 만들 때 쓴다. 아래 단계의 경로·명령은 대상 폴더 기준이고, 하위 폴더면 다음만 다르다.
- `.claude/`와 기능 문서(`docs/`·`specs/`)는 저장소 루트에 하나만 둔다.
- `CLAUDE.md`(7번): 대상 폴더에 만들고, import는 상대 경로(`@../.claude/stacks/<stack>.md`), 스택 import 아래에 "스택 파일의 경로·명령은 이 폴더 기준" 한 줄을 둔다. 프로젝트 개요·서비스 요구사항·SDD 방식·이슈 트래커는 루트 `CLAUDE.md`에 두고, 루트에는 `## 저장소 구성` 표(폴더 | 내용 | 스택 규칙)에 이 폴더 행을 더한다. 루트 `CLAUDE.md`가 이미 있으면 덮어쓰지 않는다.
- `README.md`(8번): 루트 하나에 `## <폴더>` 섹션(실행·환경 변수·API/화면 표)으로 더한다. 명령은 `cd <폴더> && ...`로 쓴다. 템플릿이 대상 폴더에 만든 `README.md`는 지운다.

1. **확인**: 저장소 루트의 `.claude/stacks/fastapi.md`와 `.claude/skills/sdd-feat/`·`.claude/skills/sdd-speckit/`가 있는지 본다. 없으면 `.claude` 서브모듈이 초기화되지 않은 것이므로 `git submodule update --init`을 안내하고 멈춘다. 대상 폴더에 `src/`가 이미 있으면 덮어쓰지 말고 무엇을 할지 묻는다.
2. **질문 한 번에 하기**(AskUserQuestion, 루트 `CLAUDE.md`·문서에 이미 정해진 값은 묻지 않고 쓴다): SDD 방식(`sdd-speckit` (Recommended): spec-kit 단계·산출물 / `sdd-feat`: PRD → SPEC → PLAN → TASK → IMPLEMENT) / 서비스 한 줄 설명 / DB(MongoDB, PostgreSQL, 둘 다, 없음) / 연동할 외부 시스템(없음 가능) / 이슈 트래커: GitHub Project owner·Project 번호(없음 가능. 있으면 `gh project view <번호> --owner <owner>`로 제목 확인).
3. **uv 프로젝트 생성**
   - `uv init --bare --python 3.11` (이미 `pyproject.toml`이 있으면 생략)
   - `uv add fastapi uvicorn` / `uv add --dev ruff pytest pytest-asyncio httpx2` (최신 Starlette의 TestClient는 `httpx2`를 쓴다)
   - DB 드라이버: MongoDB → `uv add pymongo`, PostgreSQL → `uv add "sqlalchemy[asyncio]" asyncpg`. 둘 다면 모두
   - DB가 있으면 `uv add --dev testcontainers` (repository 테스트용, 실행할 때 Docker 필요)
   - `pyproject.toml`에 추가:
     ```toml
     [tool.uv]
     package = false

     [tool.pytest.ini_options]
     pythonpath = ["."]
     testpaths = ["tests"]
     asyncio_mode = "auto"
     asyncio_default_fixture_loop_scope = "function"
     ```
4. **디렉터리 생성**: `.claude/stacks/fastapi.md` "레이어드 아키텍처" 표의 디렉터리를 만들고 각각 `__init__.py`를 둔다(`src/`, `src/core/db/`, `src/core/exception/` 포함). `tests/`도 만든다(`__init__.py` 없음).
5. **기본 코드**: 이 스킬의 `files/`를 복사한다.
   - `files/my_exception.py` → `src/core/exception/my_exception.py`
   - `files/main.py` → `src/main.py`
   - `files/test_main.py` → `tests/test_main.py` (스모크 테스트)
   - DB가 있으면 고른 DB의 `files/db_postgres.py`·`files/db_mongo.py` → `tests/`, `tests/conftest.py`에 `pytest_plugins = ["tests.db_postgres", "tests.db_mongo"]`(고른 것만)
   - `src/core/db/<db>.py`: 선택한 DB의 연결 모듈(둘 다면 하나씩). 접속 정보는 환경 변수에서 읽고 기본값은 localhost. DB가 없으면 생략.
   - 외부 시스템이 있으면 `src/services/<name>_service.py`에 빈 래퍼 클래스 하나.
6. **`.gitignore`**: `__pycache__/`, `*.py[oc]`, `.venv`, `.env`, `.ruff_cache/`, `.pytest_cache/`
7. **`CLAUDE.md`** (2번 답변으로 채운다)
   ```markdown
   # CLAUDE.md
   이 프로젝트에만 해당하는 내용만 둔다. 어느 FastAPI 프로젝트에도 맞는 규칙(레이어, 의존성 주입, 에러 처리, 테스트 등)은 아래 스택 파일에 있다.

   스택 규칙: @.claude/stacks/fastapi.md

   ## 프로젝트 개요
   <이 서비스가 무엇을 하는지 1~2줄>. 스택: FastAPI + <DB> + <외부 시스템>.

   ## 고유 모듈
   - <경로>: <역할 한 줄. 함께 고쳐야 하는 곳이 있으면 그것도>
   - SDD 방식: `<방식>` (`<방식 방법론>`). 기능 문서는 `<방식 기능 문서>`
   - 이슈 트래커: GitHub Project (SDD 스킬이 `.claude/skills/sdd-feat/tracker-github.md`의 명령으로 연동, 비어 있으면 연동 안 함)
     - owner: `<owner>`
     - Project 번호: `<번호>`, 제목: `<제목>`
     (2번에서 "없음"이면 이 항목을 지운다)

   ## 서비스 요구사항
   - <서비스 전체에 걸친 비즈니스 규칙. 기능 단위 요구사항은 <방식 기능 요구사항 위치>에 쓴다>
   ```
8. **`README.md`**
   ```markdown
   # <프로젝트 이름>
   <서비스 한 줄 설명>

   ## 요구 사항
   - Python 3.11+, uv, <DB>, <외부 시스템>, Docker(DB가 있으면 테스트용)

   ## 실행
   git submodule update --init   # .claude (ai-shared-dev-toolkit)
   uv sync
   uv run uvicorn src.main:app --reload
   → http://localhost:8000/docs

   ## 환경 변수
   | 이름 | 기본값 | 설명 |

   ## API
   | Method | Path | 설명 |
   (기능을 구현할 때마다 추가)

   ## 개발
   uv run ruff check . / uv run ruff format .
   uv run pytest
   - 코드 규칙: .claude/stacks/fastapi.md
   - 개발 프로세스(SDD): <방식 방법론> — 기능은 <방식 첫 명령>으로 진행
   ```
9. **확인**: `uv run ruff check .`, `uv run ruff format .`, `uv run pytest`가 모두 통과해야 한다.
10. **보고**: 만든 파일 목록, 고른 SDD 방식, 다음 할 일("`<방식 첫 명령>`으로 첫 기능 시작")을 알려준다.
