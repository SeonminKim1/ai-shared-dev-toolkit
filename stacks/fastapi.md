# FastAPI 스택 규칙

언어와 무관한 SDD 방법론(`.claude/skills/sdd-feat/process.md`)에 FastAPI + Python 규칙을 더한 스택 파일이다. 적용 프로젝트의 `CLAUDE.md`가 `@.claude/stacks/fastapi.md`로 import한다. **같은 스택의 어느 프로젝트에도 맞는 내용만** 둔다. 이 프로젝트에만 해당하는 모듈·요구사항은 `CLAUDE.md`에 둔다.

- **SDD**: 기능 추가·수정은 `/sdd-feat`(`.claude/skills/sdd-feat/process.md`)으로 진행하고, 기능 문서는 `docs/NNN-<feature-name>/`에 둔다. spec 없이 구현하지 않고, spec·plan에 없는 상황은 추측하지 말고 묻는다.
- **새 프로젝트**: `src/`가 없으면 `/sdd-init-fastapi`로 먼저 프로젝트를 세팅한다.

## 스택 연결 값
SDD 방법론(`process.md`)의 단계에서 스택마다 달라지는 값이다.

| 항목 | 값 |
|---|---|
| **레이어** | Router → Service → Repository (아래 "레이어드 아키텍처"). PLAN "변경 파일"은 `src/schemas/`, `src/models/`, `src/repository/`, `src/services/`, `src/routers/`, `src/core/` / `src/main.py` 순서로 적는다 |
| **에러 표현** | `ErrorEnum` 항목 / 상태 코드 (아래 "Error Handling") |
| **TASK 기본 순서** | T1 models/schemas 정의 → T2 repository 쿼리 + 실제 DB 테스트, T3 `ErrorEnum` 항목 추가 → T4 service 로직 + service 테스트 → T5 router 연결(컴포넌트는 lifespan 등록), 정상/에러 케이스 확인, 문서 갱신 |
| **컴포넌트 구동 위치** | FastAPI lifespan 백그라운드 태스크 |
| **확인 명령** | `uv run ruff check .`, `uv run ruff format .`, `uv run pytest` |
| **동작 확인 방법** | 서버의 `/docs`(Swagger UI)에서 직접 호출, `/redoc`에서 문서 확인 |
| **데이터 변경** | 컬렉션·테이블 / 필드 / 인덱스·유니크 제약 / 기존 데이터 마이그레이션. 정하기 전에 아래 "DB 설계"의 파일을 읽는다 |
| **엣지 케이스** | 권한(남의 리소스, 식별자 없음·잘못됨), 같은 요청의 동시·중복 처리(멱등성), DB 실패·타임아웃. 코드에서는 유니크 인덱스·트랜잭션·락·재시도로 지킨다 |
| **README 갱신 대상** | API 표(Method, Path, 설명) |
| **추가 완료 항목** | `/redoc`에서 요청·응답 example이 실제 값으로 보이는지 확인 (아래 "API 문서 (OpenAPI)") |

## Python 규칙
- 패키지 관리·가상환경·스크립트 실행은 `uv`만 쓴다(`pip`/`venv` 금지).
- lint·포맷은 `ruff`만 쓴다(`black`/`flake8`/`isort` 금지).
- 타입 힌트 필수. 모든 public 함수는 return type을 명시한다.
- 함수/변수는 snake_case.
- 프로젝트에서 정의한 함수에 인자를 3개 이상 넘길 때는 키워드 인자로 쓴다(예: `service.list_jobs(owner_id=..., limit=..., cursor=..., status=...)`). 위치만 보고 어느 값이 어느 인자인지 헷갈리지 않게 하기 위함이다. 표준·외부 라이브러리 호출(`datetime(...)`, `monkeypatch.setattr(...)` 등)은 제외한다. 함수를 담는 dict·변수의 타입은 `Callable` 대신 인자 이름이 있는 `Protocol`로 둔다(`Callable`은 키워드 호출을 표현하지 못한다).
- 검증 함수 이름: 틀리면 예외를 던지는 함수는 `validate_<대상>`(예: `validate_user_id`), 참/거짓만 돌려주는 함수는 `is_<대상>`(예: `is_user_id`).
- 모든 함수와 복잡한 로직에는 짧지만 빠른 이해에 도움이 되는 주석을 단다.
- `models/`·`schemas/`의 Pydantic 필드에는 `Field(description=...)`로 설명을 단다(의미, 형식·제약, 누가 값을 정하는지). `schemas/`의 설명은 `/docs`에 그대로 노출된다.

## 테스트
- `pytest`로 작성하고 `uv run pytest`로 실행한다. 테스트 파일은 `tests/test_<대상>.py`.
- **service 테스트가 핵심이다.** 비즈니스 규칙(쿼터, 소유권, 상태 전이 등)마다 정상/에러 케이스를 하나 이상 둔다. repository·외부 클라이언트는 `monkeypatch`나 가짜 객체로 대체한다.
- **repository 테스트는 실제 DB로 한다.** 쿼리, 유니크 제약, 트랜잭션, 동시 요청은 가짜 객체로 확인할 수 없다. `tests/db_postgres.py`의 `postgres_engine`, `tests/db_mongo.py`의 `mongo_db` fixture를 쓴다. Docker 컨테이너에 테스트마다 빈 데이터베이스를 만든다. PostgreSQL은 fixture가 마이그레이션까지 적용하고, MongoDB 인덱스는 앱과 같은 코드로 먼저 만든다. 개발·운영 DB에는 붙지 않는다. MongoDB 컨테이너는 단일 노드라 트랜잭션은 시험할 수 없다.
- 외부 시스템에는 어떤 테스트도 붙지 않는다.
- router 테스트는 `fastapi.testclient.TestClient`로 상태 코드와 응답 형태만 확인한다.
- async 함수는 `async def test_...`로 그대로 쓴다(`asyncio_mode = "auto"`).

## 레이어드 아키텍처
요청 흐름은 반드시 **Router → Service → Repository** 순서를 따른다. "간단한" 엔드포인트라도 레이어를 건너뛰지 않는다.

| 위치 | 역할 | 금지 |
|---|---|---|
| `src/routers/` | HTTP 계층만: 요청 파싱 → `services/` 함수 하나 호출 → 결과 반환 | 비즈니스 로직, `repository/`·외부 클라이언트 직접 호출, raw dict·`models/` 객체 반환 |
| `src/schemas/` | 라우터의 요청/응답 Pydantic 모델. 리소스당 요청·응답 모듈을 나눈다(`routers/<name>_router.py` ↔ `schemas/<name>_request.py`·`schemas/<name>_response.py`). 여러 라우터가 함께 쓰는 것은 `common_request.py`(공통 헤더 등)·`error_response.py`(에러 응답). 모델만으로 검증할 수 없는 요청 파싱(예: 같은 쿼리 중복 지정 거절)은 그 요청 모듈에 dependency 함수로 두고, 결과를 요청 모델로 돌려준다 | 라우터가 참조하는 모델은 이것뿐 |
| `src/services/` | 비즈니스 로직(검증/변환). 영속화는 `repository/`로, 외부 클라이언트는 직접 호출. 도메인 객체 또는 완성된 응답 객체 반환 | `routers/` import |
| `src/repository/` | DB 접근(쿼리/CRUD)만 | `routers/`·`services/` 호출 |
| `src/models/` | 내부/도메인 모델, DB document 모델(`schemas/`와 구분). 도메인 하나의 모델은 `<도메인>_models.py`(아래 "파일 이름") | |
| `src/core/` | 공통 인프라: DB 연결(`core/db`), 예외(`core/exception`) 등 | |
| `src/core/dependencies.py` | service·repository·외부 래퍼의 실제 객체 조립(아래 "의존성 주입") | |
| `src/main.py` | 앱 엔트리포인트(`app = FastAPI()`), 라우터·예외 핸들러 등록 | |

**파일 이름**: 파일 이름만 보고 레이어와 역할을 알 수 있게 접미사를 붙인다. `<name>`은 snake_case 단수(예: `job`, `user_job`).

| 위치 | 파일 이름 | 예 |
|---|---|---|
| `src/routers/` | `<name>_router.py` | `job_router.py` |
| `src/schemas/` | `<name>_request.py`, `<name>_response.py` | `job_request.py`, `job_response.py` |
| `src/services/` | `<name>_service.py` (비즈니스 로직 클래스, 외부 시스템 래퍼) | `user_job_service.py`, `k8s_service.py` |
| `src/repository/` | `<name>_repository.py` | `user_job_repository.py` |
| `src/models/` | `<도메인>_models.py`: DB document 모델과 그 도메인에 딸린 모델(입력 템플릿, 페이지 등)을 함께 둔다. 도메인 이름은 컬렉션 이름의 단수 | `user_job_models.py` (컬렉션 `user_jobs`) |
| `tests/` | `test_<대상 모듈 이름>.py` | `test_user_job_models.py` |

- 접미사 규칙의 예외: 여러 도메인이 함께 쓰는 정의는 내용으로 이름 짓는다(`models/enums.py`, `models/name_rules.py`). 클래스·주입 없이 import하는 순수 함수 모듈은 `<대상>_<역할>.py`로 짓는다(`services/order_pricing.py`, `services/order_cursor.py`). 이 경우 `_service`를 붙이지 않는다(주입하는 service 클래스와 구분).

- 외부 시스템 클라이언트는 `services/<name>_service.py`의 클래스 하나로 감싸고, 다른 service는 그 클래스를 통해서만 호출한다.
- 라우터가 없는 백그라운드 컴포넌트(watch, 스케줄러 등)도 DB는 `repository/`, 외부 시스템은 래퍼 클래스를 통해서만 접근한다.

## DB 설계
스키마·쿼리·인덱스를 정하거나 바꿀 때(SPEC의 모델, PLAN "데이터 변경", repository 구현) 쓰는 DB의 파일만 읽는다. 읽은 파일 이름은 `plan.md` "데이터 변경"에 남긴다. 이 파일과 `CLAUDE.md`가 우선이다.

| DB | 파일 | 쓰는 부분 |
|---|---|---|
| PostgreSQL | `.claude/vendor/supabase-postgres-best-practices/references/` | 파일 이름으로 필요한 규칙만 고른다(`schema-`, `query-`, `lock-`, `data-`, `conn-`). `security-rls-*`는 RLS를 쓸 때만. 확장 설치가 필요한 예시(`pg_uuidv7` 등)는 쓰지 않고, UUIDv7이 필요하면 앱에서 만든다 |
| MongoDB | `.claude/vendor/mongodb-schema-design/SKILL.md` | "Quick Reference"에서 필요한 규칙 파일만, "Embed/Reference Decision Framework". 접근 패턴은 spec과 코드에서 찾고 사용자에게 다시 묻지 않는다. MCP·Atlas 부분은 쓰지 않는다 |

**PostgreSQL 스키마 변경**은 Alembic 마이그레이션으로만 한다(`create_all`·직접 `ALTER` 금지).
- 테이블 모델은 `src/core/db/postgres.py`의 `Base`를 상속해 `src/models/`에 둔다.
- 모델을 고친 뒤 로컬 DB에서 `uv run alembic upgrade head` → `uv run alembic revision --autogenerate -m "<변경>"`으로 파일을 만들고 **내용을 직접 확인한다**. 이름 변경은 삭제와 추가로 잡히므로 고쳐 쓴다.
- 이미 `main`에 들어간 마이그레이션 파일은 고치지 않고 새로 만든다. 데이터가 있는 테이블에 필수 컬럼을 더할 때는 기본값이나 채우는 단계를 둔다.
- 배포할 때는 서버를 켜기 전에 `uv run alembic upgrade head`를 실행한다.

## 의존성 주입
- service·repository·외부 시스템 래퍼는 클래스로 만들고 의존 객체를 생성자로 받는다. 다른 클래스를 안에서 직접 만들지 않는다.
- 실제 객체는 `src/core/dependencies.py`에서만 조립한다. API는 FastAPI `Depends`로, 백그라운드 컴포넌트는 lifespan에서 받는다.
- 테스트는 가짜 객체를 생성자로 주입한다.
- 예외: DB·외부 시스템 의존이 없고 가짜로 바꿀 이유가 없는 함수 모듈은 클래스·주입 없이 직접 import한다. 결과가 입력만으로 정해지지 않아도(예: 솔트를 쓰는 비밀번호 해시) 해당한다. 현재 시각처럼 테스트가 값을 고정해야 하는 것은 주입한다.

## API 문서 (OpenAPI)
`/docs`(Swagger UI)와 `/redoc`(ReDoc)에서 요청·응답이 실제 값으로 보이게 한다. 스키마만 두면 ReDoc이 `"string"`, `0` 같은 의미 없는 샘플을 만든다.
- **요청 body**: `Body(openapi_examples={...})`로 대표 입력을 이름 붙여 둔다(예: 필수 필드만, 모든 필드).
- **헤더·쿼리 파라미터**: `Header(...)`·`Query(...)`에도 `openapi_examples`를 둔다.
- **정상 응답**: `responses={<상태 코드>: {"content": {"application/json": {"example": ...}}}}`.
- **에러 응답**: 엔드포인트마다 code를 나열하지 않는다. `schemas/error_response.py`에 상태 코드별 응답 문서(`ErrorResponse` 모양 + 대표 example 하나)를 두고, 그 라우터의 모든 엔드포인트가 돌려주는 것(400·500)은 `APIRouter(responses=...)`로 한 번만, 일부 엔드포인트만 돌려주는 것(예: 404)은 그 엔드포인트의 `responses`에 붙인다. `/docs`에는 실제로 돌려주는 상태 코드만 보인다.
  - 엔드포인트별 에러 code 목록의 기준은 기능 문서의 에러 표다(`docs/NNN-<feature-name>/spec.md`). `/docs`에는 엔드포인트 `description`에 그 경로만 적는다(같은 목록을 코드·테스트에 다시 쓰지 않는다).
  - 전역 핸들러의 500 본문은 핸들러와 문서가 같은 상수를 쓴다.
- example 값은 해당 schema 모듈(요청 example은 `schemas/<name>_request.py`, 응답 example은 `schemas/<name>_response.py`)에 상수로 두고 라우터가 연결만 한다.
- **테스트로 어긋남을 막는다**: 요청 example을 실제로 보내 정상 응답이 나는지, 응답 example이 응답 schema로 검증되는지 확인한다.

## CORS
화면과 같은 도메인이거나 개발 프록시를 쓰면 열지 않는다. 도메인이 다를 때만 `CORSMiddleware`에 허용할 주소를 환경 변수로 받아 넣는다. `*`는 쓰지 않는다.

## Error Handling
- 모든 비즈니스 에러는 `MyApiError(ErrorEnum.XXX)`로 던진다. `ErrorEnum` 각 항목은 `(code, status_code, message)`를 가진다.
- 예외 핸들러는 `main.py`에 등록한다.
  - `MyApiError` → `{code, message}` JSON + enum에 지정된 상태 코드
  - DB 에러 → 500
  - 기타 `Exception` → 500 (`unknown_error`)
- 500은 전역 예외 핸들러만 응답한다. 기본 코드는 `.claude/skills/sdd-init-fastapi/files/`.
