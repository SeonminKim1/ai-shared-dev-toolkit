---
name: tistory-post
description: 소재(.md/PDF)로 "잉여개발자" 티스토리 블로그 문체에 맞춘 붙여넣기용 글을 생성/갱신한다. topics/ 소재를 주거나 "글 써줘", "포스팅 만들어줘", "소재 추가"라고 할 때 사용.
argument-hint: <slug>
hooks:
  PostToolUse:
    # 스킬 훅은 세션 끝까지 남으므로 if로 post.html만 걸러 다른 스킬의 Write/Edit에서는 실행되지 않게 한다
    - matcher: "Write"
      hooks:
        - type: command
          if: "Write(**/posts/*/post.html)"
          command: "$CLAUDE_PROJECT_DIR/.claude/skills/tistory-post/hooks/on-post-edit.sh"
    - matcher: "Edit"
      hooks:
        - type: command
          if: "Edit(**/posts/*/post.html)"
          command: "$CLAUDE_PROJECT_DIR/.claude/skills/tistory-post/hooks/on-post-edit.sh"
---

# 티스토리 글 생성 (잉여개발자 스타일)

## 작성 원칙 (사용자 지시, 모든 규칙·샘플보다 우선)
1. **요약 위주.** 리스트 항목 1줄(길어도 2줄), 서술은 섹션당 1~2문장. 소재가 길어도 핵심만.
2. **이모지 금지** (h2, ⭐️, 👉, 📘, 📁 등 전부). 강조는 `<b>`만.
3. **정보는 리스트로.** 리스트 앞에 `<p><b>소제목</b></p>`.
4. **중첩 리스트 금지.** ul/ol 안에 ul/ol은 금지. 세부가 많으면 별도 `<b>소제목</b>` + 평평한 리스트로 나눈다.
   - 허용: 항목 하나의 **짧은 하위 줄 2~4개**(예시, 구성 요소, 참고 한 줄)는 li 안에서 `<br />- `로 줄바꿈해 붙인다: `<li><b>키워드 :</b> 설명<br />- 하위 1<br />- 하위 2</li>` (5줄 이상이면 소제목으로 분리)
5. **가독성 최우선.** 짧게 쓰는 것보다 바로 읽히는 게 먼저. 각 항목·표 칸이 앞 내용 없이도 이해되도록 주어·용어를 반복해도 된다 (대명사·"위와 같이" 대신 이름을 다시 쓴다).
   - 소재에만 있는 용어(내부 ID·약어·파일 섹션명 등)는 처음 나올 때 **문장 안에서 자연스럽게** 풀어 쓴다. 따로 설명 줄을 늘리지 않는다 (예: '변경 파일' → 'plan.md의 바꿀 파일 목록(예: model, service)', '수렴 phase 추가' → '찾은 일을 새 작업으로 tasks.md 맨 아래에 추가').
- 문체·서식 기준은 **최근 글(370번 이후)**. 옛 글의 습관(이모지 라벨, `<p>- ` 줄 나열, 존댓말·반말 혼용, 긴 서술)은 따르지 않고, 구성(섹션 흐름)만 참고한다.

## 파일 구조
작업 폴더(현재 디렉터리) 기준. `topics/`, `posts/`가 없으면 만든다. 이 문서의 `types/`, `templates/`, `samples/`, `reference/`, `scripts/`는 스킬 디렉터리 기준 경로.
```
topics/<slug>/01.md, 02.md, *.pdf  ← 소재 (topics/<slug>.md 단일 파일도 가능)
topics/<slug>/_digest.md           ← PDF 핵심 정리 (Claude가 작성)
posts/<slug>/post.html             ← 본문 HTML
posts/<slug>/preview.html          ← 미리보기 + 복사 버튼 (preview.sh가 생성, 직접 수정 X)
posts/<slug>/meta.md               ← 제목, 카테고리, 태그, 이미지/TODO 체크리스트
archive/<slug>/topic/, post/       ← 끝난 글 (소재와 결과물을 글 하나 폴더에 함께 보관)
```
- slug는 소재 파일/폴더 이름. 내용만 붙여넣으면 짧은 영문 kebab-case slug로 `topics/<slug>/01.md`에 저장 후 진행.
- **끝난 글 = 티스토리에 발행된 글** (또는 사용자가 더 안 쓰기로 한 글). 옮기는 방법은 워크플로우 3) 발행 완료.
- 소재 추가·수정 요청의 slug가 `archive/`에 있으면 `topics/`, `posts/`로 다시 꺼내 작업한다 (훅은 `posts/` 경로에서만 돎). `preview.sh`, `copy.sh`는 `archive/<slug>/post/`도 찾는다.

## 워크플로우
### 1) 첫 생성
1. 소재를 전부 읽는다 (파일명순). PDF가 있으면 `reference/pdf.md`를 따른다.
2. **쓰기 전에 항상 유형을 묻는다** (AskUserQuestion, 소재에 `유형:`이 있으면 생략). 아래 유형 판단표로 후보 2~3개, 1순위에 `(추천)`, 선택지마다 "소재의 어떤 신호 때문인지"와 "h2 흐름"을 한 줄씩. 카테고리·제목 후보도 같이 물어도 된다 (질문 최대 3개).
3. 정해진 유형의 `types/<type>.md`와 `templates/<type>.html`을 읽고 `post.html`, `meta.md`를 쓴다. 샘플은 구성이 애매할 때만 1개 읽는다.
4. post.html을 쓰면 훅(`hooks/on-post-edit.sh`)이 서식 규칙을 검사하고 미리보기를 만든다 (처음엔 브라우저로 열림). 훅이 위반을 알리면 고친다. **클립보드 자동 복사 금지.** "복사해줘"라고 하면 `<스킬 디렉터리>/scripts/copy.sh <slug>`.
   - post.html은 **Edit/Write로만** 고친다 (셸·스크립트로 고치면 훅이 돌지 않음). 훅 스크립트는 직접 실행하지 않는다 (stdin을 기다리며 멈춤). 수동 갱신은 `scripts/preview.sh <slug> --no-open </dev/null`.
   - 첫 생성이든 수정이든 **응답을 마치기 전 한 번** `open posts/<slug>/preview.html`로 미리보기를 띄운다 (훅은 첫 생성 때만 엶). 이미지를 새로 만들었으면 그 파일도 같이 연다.
   - 흐름도·구조도가 필요하면 `[이미지:]` 자리만 두지 말고 `reference/diagram.md`대로 PNG를 만들어 `posts/<slug>/`에 둔다 (사용자가 원할 때, 또는 meta.md 체크리스트로 제안).
5. 응답은 유형+근거 한 줄, 제목/카테고리, 파일 경로, TODO, "미리보기 열림 (복사 버튼)"만. 본문을 채팅에 다시 출력하지 않는다.

### 2) 소재 추가
- 기존 post.html을 읽고 **그 위에 통합**한다 (재작성 X, 유형 재질문 X). 사용자가 직접 고친 부분은 유지.
- 기존 섹션 보강이면 그 섹션에, 새 주제면 h2 추가 후 번호 재정렬.
- meta.md 변경 이력에 "NN.md 반영: 무엇을 어디에" 한 줄. 미리보기는 훅이 갱신.

### 3) 발행 완료
사용자가 "발행했어", "작성 완료했어 <URL>"처럼 알리면:
1. `<스킬 디렉터리>/scripts/archive.sh <slug> <URL>` 실행 (작업 폴더에서). 하는 일:
   - `topics/<slug>*` → `archive/<slug>/topic/`, `posts/<slug>/` → `archive/<slug>/post/`
   - meta.md `- 유형:` 위에 `- 상태: 발행 <URL>`
   - **발행본이 최종본**: 초안은 `post.draft.html`로 남기고, 발행본 본문을 받아 `post.html`로 교체 (이미지는 `[이미지: 파일명 / 캡션]` 자리로). meta.md 제목·미리보기는 건드리지 않는다 (땡겨와서 반영하고 끝).
2. `post.draft.html`과 `post.html`을 비교해 **사용자가 직접 고친 습관**(제목 키워드, 문구, 구조, 이미지 위치 등)을 찾는다. 반복될 만한 것만 수정안으로 만든다.
   - 수정 대상: `SKILL.md`(공통 규칙) + 그 글 유형의 `types/<type>.md`(구성·문체) + `templates/<type>.html`(뼈대). 수정안마다 어느 파일인지 적는다.
   - **스킬은 묻고 나서만 고친다.** AskUserQuestion 다중 선택(multiSelect)으로 묻고, 선택지마다 "발행본에서 바뀐 것 → 어느 파일에 어떤 규칙"을 한 줄로 쓴다 (4개 넘으면 질문을 나눈다). 고른 것만 반영 (스킬은 서브모듈이라 새 브랜치 → 커밋 → push → PR).
   - 차이가 없거나 이번 글에만 해당하는 수정뿐이면 질문하지 않고 응답에 **"스킬 개선점 없음"** 한 줄을 꼭 남긴다.
3. 응답은 옮긴 경로, 발행 제목, 스킬 개선 결과(반영한 것과 PR 링크, 또는 "스킬 개선점 없음")만.
- 발행 안 하고 접는 글: `archive.sh <slug> --hold "이유"` → `- 상태: 보류 (이유, 날짜)`.
- slug·URL·발행 여부가 애매하면(블로그 목록에서 못 찾는 등) 사용자에게 묻는다. 블로그 글 목록은 `https://yubi5050.tistory.com/category`에서 볼 수 있다.

### 4) 사실성
- 소재에 없는 **개인 경험·수치·날짜·회사명은 지어내지 않는다.** 빈 곳은 본문에 `[TODO: 필요한 것]`, meta.md에도 기록.
- 개념/실습 글은 일반 기술 지식으로 설명·예시·코드 보강 가능. 버전·명령어가 불확실하면 TODO.
- 글에 넣는 예시 코드(Python, YAML 등)는 **실행해 보지 않는다.** "직접 돌려 보진 않음" 같은 안내나 검증 TODO도 남기지 않는다.
- 링크는 소재에 있는 것과 공식 문서처럼 확실한 것만.
- 사용자가 직접 만든 도구·방식을 다루면 마무리 섹션에 `<b>실제 적용 결과</b>` + `[TODO: 써 보며 잡아낸 것·느낀 점]` 자리를 기본으로 둔다 (아직 안 해 본 것은 '정하는 중'처럼 표시).

## 블로그 정보
- 잉여개발자 (https://yubi5050.tistory.com). 카테고리는 meta.md에 `상위 / 하위`로 적는다.
  - 회고 & 기록: 프로젝트 경험기, 기타 경험 & 트러블슈팅
  - 개념 정리: 개발 인사이트, 개발 지식 정리, DB 지식, 기술 면접 대비
  - 실습 기록: Django, DRF / FastAPI, Ninja / Python Advanced / DB / JavaScript
  - 클라우드 & 데브옵스: Kubernetes & Docker / Cloud-Native / AWS / CI & CD
  - 기타: 시사, 경제 / 창고

## 제목 규칙
- 기본형 `[키워드] 제목`. 키워드는 기술명(`[Nginx] Nginx 에서 CORS 처리하기`), 글 성격(`[트러블슈팅]`, `[프로젝트 회고]`, `[자격증]`, `[경제]`, `[Utils]`, `[SW 개발]`), 연재명 중 하나.
- 기존 연재명은 주제가 맞으면 재사용: `[좋은 DB 설계하기]`, `[좋은 API 설계하기]`, `[리팩토링]`, `[디자인패턴] 분류 - 이름 (English)`, `[MSA 경험기] 프로젝트명 (N) 주제 (by. 기술)`
- 연재 번호: `(1)`, `(5-1)`, `1. 업로드 (Presigned URL)`, `Operating System 4 - …`. 기존 연재와 이어지면 다음 번호를 제안.
- 트러블슈팅/개선기는 문장형 (`~로 인해 CI가 멈춘 문제`, `~전환과 배포 환경 개선기`).
- 출처/도구는 괄호로: `(by. X)`, `(with. X)`, `(feat. X)`. 비교형은 `A와 B (ft. X/Y/Z)`도 가능.
- meta.md에 후보 2~3개 (1순위 표시).

## 유형 판단
형식은 소재 성격으로, 카테고리는 주제로 따로 고른다 (1:1 아님).

| 소재 신호 | 유형 → 파일 |
|---|---|
| 회사·프로젝트 전체, 몇 개월 기간, 단계별 한 일, 팀, 소회 / 프로젝트 연재, KPT | C. 프로젝트 회고 → `project-retro` |
| 시스템·환경을 바꾼 일 (기존 → 문제 → 변경 → 전후 비교) / 리팩토링 전후 코드 / 설계안 1안·2안 비교 | D. 개선기·적용기 → `improvement` |
| 에러·장애 하나 (증상 → 원인 → 해결) / 같은 주제 이슈 모음 / 짧은 실무 메모 / 실무 팁 몇 가지 | E. 트러블슈팅 → `troubleshooting` |
| 자격증·시험 응시 | F. 자격증 후기 → `review` |
| 컨퍼런스·세미나·전시회 참관 | G. 세미나 후기 → `seminar` |
| 영상·책·아티클 내용 정리, 비개발 주제(경제 등) | H. 요약 → `summary` |
| 발표 자료 목록, 좋은 글·링크 모음 | I. 자료 공유 → `archive` |
| 코드가 절반 이상, "예제", "따라하기", 설치·설정 단계 | B. 실습 기록 → `practice` |
| 개념 정의, A vs B, 설계 기준, 도구 선택 과정, 연재 개념(디자인 패턴) | A. 개념 정리 → `concept` |

- 우선순위: 사용자 명시 > F/G/H/I 신호 > 경험 범위(C 전체 / D 변경 하나 / E 이슈 하나) > B vs A.
- 카테고리: 장기 프로젝트·시스템 개선은 `회고 & 기록 / 프로젝트 경험기`, 단일 이슈·세미나·자격증은 `기타 경험 & 트러블슈팅`. 실무 판단은 `개념 정리 / 개발 인사이트`, 일반 지식·디자인 패턴은 `개발 지식 정리`, DB는 `DB 지식`. 인프라 예제는 `클라우드 & 데브옵스 / *`(Jenkins·브랜치 전략은 CI & CD), 프레임워크 예제는 `실습 기록 / *`(370번 이후엔 거의 안 씀). 개인 세팅 메모는 `기타 / 창고`.

## 공통 문체
- **개조식 명사형 종결** 기본: `~함`, `~됨`, `~필요`, `~가능`, `~임`, 마침표 자주 생략.
- 서술 문단: 개요는 존댓말, 회고·배경·마치며는 반말 평서체 (유형 파일에 따로 있으면 그것을 따른다).
- 핵심 구절(설계 대상, 질문)은 **작은따옴표로 감싼다**: `<b>'무엇을 설계해야 하는가'</b>`, `'모델을 호출하는 것'을 설계`.
- 용어 병기: `멱등성(Idempotency)`. 예시는 괄호로 구체 상황: `(예시: 결제 금액을 10,000원에서 100원으로 조작해서 …)`
- 자주 쓰는 표기: `ex)`, `→`/`->`, `A > B`, `결론 :` 한 줄, `(with. X)`. `결론 :`은 짧게 끊기보다 인과가 드러나게 쓴다 (`A가 커질수록 B 필요성이 부각되어, C로 이어짐`). 의견은 `개인적으로는 ~ 싶다`처럼 짧게. Q&A는 `<b>Q.1 질문</b>` + 답은 인용구.
- 관련 이전 글은 도입에 링크 한 줄 (URL은 소재에 있거나 사용자가 준 것만).
- AI 문체("~에 대해 알아보겠습니다", "결론적으로 ~라고 할 수 있습니다", 과장 수식어)와 인사말 금지. 바로 본론.

## HTML 서식 (티스토리 기본모드 붙여넣기)
post.html은 **본문 조각만** (`<html>/<head>/<body>` 없이). 복사 버튼이 rich text로 복사하고 사용자가 기본모드에 Cmd+V 한다. 깨지는 요소를 사용자가 알려주면 이 섹션에 대체 방법을 기록한다.
- 확인됨 (26.10.29): 기본모드 붙여넣기 시 h2 인라인 스타일이 제거되지만 **그대로 쓴다** (사용자가 에디터에서 처리, 따로 안내 X). `copy.sh --html`은 요청 시에만.

정확히 아래 스니펫을 쓴다:
```html
<h2 style="box-sizing: border-box; border-right-width: 0px; border-top-width: 0px; border-left: #43587F 6px solid; border-bottom: #e0e0e0 2px solid; line-height: 1.5; margin-right: 0px; padding: 3px 5px 3px 10px;" data-ke-size="size26">1. 제목</h2>
<h3 data-ke-size="size23">1. 단계명</h3>
<h4 data-ke-size="size20">1. 단계명</h4>
<p data-ke-size="size16">내용</p>
<p data-ke-size="size16">&nbsp;</p>
<p data-ke-size="size16"><b>1) 소제목</b></p>
<ul style="list-style-type: disc;" data-ke-list-type="disc">
<li><b>키워드 :</b> 설명</li>
</ul>
<ol style="list-style-type: decimal;" data-ke-list-type="decimal">
<li><b>키워드</b>: 설명</li>
</ol>
<hr contenteditable="false" data-ke-type="horizontalRule" data-ke-style="style2" /><!-- 회고 단계 사이 -->
<hr contenteditable="false" data-ke-type="horizontalRule" data-ke-style="style1" /><!-- 해결 뒤 부가 섹션 앞 -->
<table style="border-collapse: collapse; width: 100%;" border="1" data-ke-align="alignLeft" data-ke-style="style12">
<tbody>
<tr><td><b>구분</b></td><td><b>설명</b></td></tr>
<tr><td>A</td><td>설명</td></tr>
</tbody>
</table>
<pre class="python" data-ke-language="python" data-ke-type="codeblock"><code>print("hello")</code></pre>
<blockquote data-ke-style="style2">
<p data-ke-size="size16">핵심 한 문장</p>
</blockquote>
<code>alembic upgrade head</code>
<a href="https://..." target="_blank" rel="noopener">링크 텍스트</a>
<p data-ke-size="size16">[이미지: 무엇을 보여줄지 / 캡션]</p>
```
- 코드블록 내용은 HTML 이스케이프 (`&lt; &gt; &amp;`), 줄바꿈·들여쓰기 유지. language는 python, bash, yaml, json, java, javascript, sql, plaintext(폴더 트리) 중 하나.
- h2 앞과 블록(소제목+리스트, 소제목+표) 사이에 `&nbsp;` 빈 문단 하나. **표 뒤에 다음 소제목이 올 때도** 빈 문단을 넣는다.
- 소제목: 아래에 리스트·표 하나만 오면 `<p><b>1) 소제목</b></p>`, 리스트 + 인용구처럼 **여러 블록을 묶는 소제목이면 h4** (`<h4 data-ke-size="size20"><b>1) 소제목</b></h4>`).
- 인용구가 2문장 이상이면 **문장마다 `<br />`로 줄바꿈** (`문장1. <br />문장2`). 흐름·해석을 담은 인용구는 `→` 대신 **연결어로 인과를 서술**한다 (`~하는 계기가 됨`, `결국 ~로 이어지게 됨`).
- 섹션 끝 요약 한 줄은 번호 없이 `<p><b>라벨 :</b> 한 줄</p>`로 쓰고, 앞에 빈 문단을 둔다 (예: `<b>흐름 읽기 :</b> …`).
- 표 칸에 항목이 2개 이상이면 `- 항목1<br />- 항목2`로 줄을 나눈다 (한 칸에 쉼표로 길게 잇지 않음). 묶음·구분 칸의 긴 라벨도 `요구사항<br />정하기`처럼 줄바꿈 가능.
- 인라인 스타일은 h2 외에 넣지 않는다.

## meta.md 형식
```markdown
# 제목
1. [키워드] 제목 ← 추천
2. ...

- 유형: A. 개념 정리 (근거 한 줄)
- 카테고리: 개념 정리 / 개발 지식 정리
- 태그: 태그1, 태그2, ... (5~10개, 한글/영문 혼용)

## 이미지 체크리스트
- [ ] 섹션 2: 흐름도

## TODO (확인 필요)
- [ ] 회고 2단계 기간 정보 없음

## 변경 이력
- 01.md: 초안 생성
```

## 참고 자료
- `types/<type>.md`: 유형별 구성·변형·대표 샘플 번호 (작성 시 해당 유형 1개만 읽음)
- `samples/<번호>_<유형>_<키워드>.txt`: 유형별 대표 글 11개. 평소엔 읽지 않는다.
- 샘플이 없는 변형은 유형 파일에 적힌 원문 번호를 `https://yubi5050.tistory.com/<번호>`에서 본다.
