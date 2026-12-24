# arch-diagram

기술 로고가 들어간 아키텍처 그림을 JSON 원본에서 SVG로 만드는 스킬. `/sdd-feat`과 `/sdd-docs`가 아키텍처 다이어그램을 갱신할 때 쓰고, 직접 실행할 수도 있다.

![배포 구조 예시](examples/deployment.svg)

## 사용
```
/arch-diagram 이 프로젝트의 배포 구조
/arch-diagram docs/architecture/overview.json 에 Redis 추가
```

스크립트만 직접 써도 된다.
```sh
.claude/skills/arch-diagram/scripts/build.sh docs/architecture/overview.json          # overview.svg
.claude/skills/arch-diagram/scripts/build.sh docs/architecture/overview.json --png    # PNG도 남김 (--html: 클릭해 보는 버전)
```

## 필요한 것
Git, Node 18+, uv, Python 3, Chrome 또는 Chromium. macOS와 Linux(Debian 컨테이너)에서 확인했다. Linux에는 한글 글꼴이 있어야 한다(없으면 한글이 □로 나온다. Debian은 `fonts-noto-cjk`). 컨테이너처럼 root로 돌릴 때는 `--no-sandbox`를 붙여 Chrome을 부르는 스크립트를 만들어 `CHROME=<그 경로>`로 지정한다.

처음 한 번 Archify와 로고를 `~/.cache/arch-diagram`에 받는다(약 50MB). 지우면 다음 실행 때 다시 받는다.

## 동작
```
<이름>.json ─ Archify(검사·배치) ─ SVG ─ logos.py(로고 교체·글자 넘침 검사) ─ <이름>.svg
<이름>.logos.json ──────────────────────┘
```

- Archify의 로고는 작은 배지뿐이고 없는 것도 있어(Traefik, Jupyter) SVG에서 바꿔 넣는다.
- 로고가 SVG 안에 들어 있어 GitHub README에서 바로 보인다. 라이트 배경 고정이다.

| 파일 | 내용 |
|---|---|
| `scripts/setup.sh` | Archify·로고 내려받기. 버전 고정 |
| `scripts/build.sh` | 그림 하나 만들기 |
| `scripts/logos.py` | 로고 넣기, 글자 넘침 검사 |
| `reference/layout.md` | 좌표·간격·선 규칙 |
| `examples/` | 복사해서 시작하는 예시 두 개 |
| `logos/` | 로고 패키지에 없는 것 |

Archify 버전을 올릴 때는 `setup.sh`의 태그와 커밋을 함께 바꾸고 예시 두 개를 다시 만들어 눈으로 확인한다. `logos.py`가 Archify의 SVG 구조(`data-node-id`)에 기대기 때문이다.

## 출처
- [Archify](https://github.com/tt-a1i/archify) (Apache-2.0): 저장소에 넣지 않고 내려받아 쓴다.
- [diagrams](https://github.com/mingrammer/diagrams) (MIT): 로고 이미지. 로고의 상표권은 각 회사에 있다.
