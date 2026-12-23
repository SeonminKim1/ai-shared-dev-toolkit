---
name: sdd-arch-diagram
description: 기술 로고가 들어간 아키텍처·배포 구조 그림을 README·문서용 SVG로 만든다. 시퀀스·ERD·상태·워크플로 같은 로고 없는 그림도 같은 스타일로 만든다. "아키텍처 그림 그려줘", "구성도 만들어줘", "배포 구조 그림"이라고 하거나 기존 그림을 다시 그리거나 고칠 때 사용.
argument-hint: <그릴 내용 또는 고칠 그림 경로>
---

# 아키텍처 그림

대상: $ARGUMENTS

그림 원본은 JSON이고, `<스킬 디렉터리>/scripts/build.sh`가 Archify로 그린 뒤 컬러 기술 로고를 넣어 SVG를 만든다. SVG를 손으로 고치지 않는다.

## 유형
| 그릴 것 | `diagram_type` | 로고 |
|---|---|---|
| 구성 요소와 연결, 배포 구조 | `architecture` | 넣는다(`<이름>.logos.json`) |
| 호출 순서 / 절차 / 데이터 흐름 / 상태 / 테이블 | `sequence` / `workflow` / `dataflow` / `lifecycle` / `erd` | 없음. Archify 기본 그림 |

## 진행
1. **사실 확인**: 코드·매니페스트·문서에서 구성 요소와 연결을 확인한다. 확인하지 못한 연결은 그리지 않는다. 기존 그림을 다시 그릴 때는 빠진 내용이 없는지 비교하고, 뺀 것은 보고한다.
2. **나누기**: 한 그림은 한 질문에만 답한다("누가 무엇을 하나", "요청이 어디로 가나"). 상자가 15개를 넘으면 나눈다.
3. **원본 쓰기**: 프로젝트의 그림 폴더(없으면 `docs/architecture/`)에 `<이름>.json`을 쓴다.
   - `architecture`: [reference/layout.md](reference/layout.md)를 읽고, 가까운 예시를 복사해 고친다. 한 줄 흐름은 `examples/overview.json`, 겹친 상자가 많으면 `examples/deployment.json`.
   - 그 밖: `scripts/setup.sh`가 출력하는 첫 번째 경로의 `examples/*.<유형>.json`과 `schemas/<유형>.schema.json`을 따른다.
4. **로고**: `<이름>.logos.json`에 `{"상자 id": "로고 이름"}`을 쓴다. 이름은 `setup.sh`가 출력하는 두 번째 경로에서 찾는다(예: `programming/framework/fastapi`). 없는 로고는 배경이 투명한 정사각형 PNG를 그림 폴더에 두고 `"파일.png"`로 쓴다. 스킬에 든 것: `jupyter`.
5. **만들기**: `scripts/build.sh <그림 폴더>/<이름>.json`. 실패하면 출력된 "고치는 법"대로 원본을 고쳐 다시 실행한다. `quality_profile`을 낮춰서 통과시키지 않는다.
6. **눈으로 확인**: 출력된 미리보기 PNG를 Read로 연다. 자동 검사가 못 잡는 것을 본다: 라벨이 상자 테두리에 걸침, 상자 이름이 가려짐, 선이 엉뚱한 상자를 지나감, 큰 빈 공간. 있으면 고치고 다시 본다.
7. **넣기**: README·문서에는 SVG를 `![설명](docs/architecture/<이름>.svg)`로 넣는다. JSON 두 개와 SVG를 함께 커밋한다.

## 지킬 것
- IP 주소, 계정, 토큰, 내부 호스트 이름은 그림에 넣지 않는다.
- 핵심 흐름만 `emphasis`로 강조하고 나머지는 기본 선으로 둔다. 다 강조하면 아무것도 보이지 않는다.
- 한 문서 안의 그림은 모두 같은 스타일로 둔다. 일부만 바꾸면 남은 그림을 알린다.
