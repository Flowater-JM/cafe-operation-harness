---
name: cafe-poster
description: {{CAFE_DISPLAY_NAME}}의 매장 공지·포스터·메뉴판·<map-service> 포스트를 디자인하는 스킬. "공지 만들어", "포스터", "메뉴판", "매장 공지", "<map-service> 포스트", "행사 포스터", "이벤트 안내", "휴무 안내", "신메뉴 포스터" 요청 시 반드시 사용할 것. brand.yaml 기반 일관된 브랜드 디자인(딥 퍼플 + 크림)으로 HTML + PNG + PDF를 생성한다. 후속 요청("문구만 바꿔", "색만 바꿔", "다른 버전")도 지원.
---

# cafe-poster — {{CAFE_DISPLAY_NAME}} 브랜드 디자인

> 🟢 **PARTIALLY ACTIVE (2026-04-21 확정)**: 이 스킬의 산출 경로(`designs/map_service/`)는 실제 사용 중 (2026-04-20 모닝 포스트 패키지). 다만 포스터 생성 자체는 현재 상위 세션이 직접 HTML→PNG 렌더로 처리하고 있어 스킬 경로로 호출되지는 않음. 공지 발행은 대시보드 `notices.html` 허브를 통해 이뤄짐. `reports/operation_audit.md` TOP #5 (poster_harness 서브 하네스) 참조.

## Phase 0: 컨텍스트 확인

1. 사용자 요청에서 **템플릿 타입** 판별:
   - 휴무·영업시간 → `notice`
   - 신메뉴 소개 → `new_menu`
   - 할인·이벤트 → `event`
   - 메뉴판 전체 → `menu_board`
   - <map-service> 업로드용 → `naver_post`
2. **출력 포맷** 확인:
   - 명시 없으면 기본: A4 인쇄 + <map-service> 1080x1080 동시 생성
   - "매장 TV" 언급 → 1920x1080 추가
3. 동일 slug 존재 시 기존 파일을 v1으로 이동

## Phase 1: 디자인 명세 작성

`poster-designer` 에이전트 호출:
- 입력:
  - `brand/brand.yaml` (자동 로드)
  - `brand/logo/gail_logo.png` (자동 로드)
  - 사용자 프롬프트 (공지 내용, 날짜, 메뉴, 행사 등)
  - (선택) `data/menu.yaml` — 메뉴판 템플릿 사용 시
- 출력:
  - `designs/{category}/{slug}/DESIGN.md` (텍스트 설계)
  - `designs/{category}/{slug}/{slug}_a4.html` (인쇄용 HTML)
  - `designs/{category}/{slug}/{slug}_1x1.html` (네이버 정방형 HTML)
  - (선택) 추가 포맷별 HTML

## Phase 2: 이미지/PDF 변환 안내

HTML 자체 완결 형식으로 생성되므로, 사용자가 다음 중 선택:

**옵션 A (권장)**: Claude에 "PNG로 캡처해줘" 요청 → Playwright MCP로 자동 캡처
**옵션 B**: 브라우저에서 HTML 열고 인쇄 → PDF 저장
**옵션 C**: 브라우저 캡처 확장 프로그램으로 PNG 저장

스킬이 HTML을 생성한 후, 사용자가 "PNG로 변환해줘" 요청 시 Phase 3 실행.

## Phase 3: PNG 변환 (선택, 사용자 요청 시)

playwright MCP 사용:
- 각 HTML을 지정된 viewport로 로드
- full-page screenshot → PNG 저장
- 저장 경로: `designs/{category}/{slug}/{slug}_{size}.png`

## Phase 4: <map-service> 캡션 동반 제공

`naver_post` 타입일 때 항상 함께 생성:

```
🟣 [오늘의 가일]

따뜻한 한 잔으로 하루를 시작해보세요.
{{CAFE_NAME}}의 시그니처 원두 — <supplier-coffee> 코케 허니 (에티오피아 · 허니 프로세싱)로
천천히 내린 커피가 기다리고 있어요.

📍 {{CAFE_NAME}} (과천)
⏰ 평일 08:00 – 18:30 · 피크(11:30~13:00) 주문 집중

#{{CAFE_NAME}} #과천카페 #<supplier-coffee> #코케허니 #싱글오리진
```

> ⚠️ **영업시간·시그니처·가격은 `brand/brand.yaml` v1.1 · `data/weekly_beans.yaml` 을 단일 소스로 참조하세요.** 이 예시는 발행 시점의 실값으로 치환되어야 합니다.

캡션은 `designs/map_service/{slug}/CAPTION.txt`로 저장.

## Phase 5: 사용자 보고

```
🎨 포스터 생성 완료: "어린이날 휴무 안내"

📁 designs/posters/holiday_0505/
  - DESIGN.md (설계 명세)
  - holiday_0505_a4.html (A4 인쇄용)
  - holiday_0505_1x1.html (<map-service>용)

📝 캡션: designs/map_service/holiday_0505/CAPTION.txt

👉 PNG/PDF로 변환하려면 "이거 PNG로 뽑아줘" 요청해주세요.
```

## 에러 핸들링

- **brand.yaml 누락**: 기본값으로 진행 + 경고
- **로고 파일 깨짐**: 텍스트 로고로 대체
- **메뉴판에 가격 누락**: placeholder `{가격}`로 표시 + 사용자 확인 요청
- **불명확한 프롬프트**: "어떤 템플릿을 사용할까요? (1) 공지 (2) 신메뉴 (3) 이벤트 (4) 메뉴판 (5) <blog-platform>" 확인

## 후속 작업

- "문구만 바꿔": DESIGN.md의 텍스트만 수정 후 HTML 재생성 (레이아웃 유지)
- "다른 색상으로": brand.yaml에 영향 없이 해당 포스터만 override
- "가로로": 세로 디자인을 가로 비율로 재편집

## 테스트 시나리오

### 정상 흐름 — 휴무 공지
1. 사용자: "5월 5일 어린이날 휴무 공지 포스터 만들어줘"
2. poster-designer가 notice 템플릿으로 A4 HTML + 네이버 1080x1080 HTML + 캡션 생성
3. 사용자 확인 후 "PNG로 뽑아줘" → Phase 3 실행

### 정상 흐름 — 신메뉴
1. 사용자: "바닐라라떼 신메뉴 포스터"
2. poster-designer가 new_menu 템플릿 + menu.yaml에서 가격 로드
3. 4개 포맷(A4, 정방형, 세로형, TV) HTML 생성

### 에러 흐름
1. 사용자: "포스터 만들어"
2. 불명확 → 템플릿 선택 확인 요청
