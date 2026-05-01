---
name: cafe-weekly
description: {{CAFE_DISPLAY_NAME}}의 주간 종합 리포트를 생성하는 스킬. "주간 리포트", "이번 주 카페", "주간 정산", "주간 매출 분석", "지난 주 정리", "카페 주간 보고서" 요청 시 반드시 사용할 것. 매출·지출·재고·베스트메뉴·요일패턴을 A4 1장으로 종합하여 reports/weekly/에 Markdown + HTML 두 포맷으로 저장한다. 후속 요청("주간 리포트 다시", "저번 주 수정")도 지원.
---

# cafe-weekly — {{CAFE_DISPLAY_NAME}} 주간 리포트

> ⚠️ **STANDBY (2026-04-21 확정)**: 이 스킬은 **실행 이력이 없습니다**. `reports/weekly/` 빈 폴더. 주간 분석은 `reports/yoy_2026_vs_2025.{md,html}` + 대시보드 `sales.html` 임베드 YoY 섹션이 대체. 정기 주간 자동화가 요청되면 재가동. `reports/operation_audit.md` TOP #2.

## Phase 0: 컨텍스트 확인

1. 대상 주차 결정:
   - 사용자가 명시 (`2026년 16주차`, `지난 주`, `이번 주`)
   - 없으면 `지난 완료된 주` (오늘 날짜 기준 바로 직전 월~일)
2. `reports/weekly/week_{YYYY-WW}.md` 존재 시 → 기존 파일 `_workspace_prev/` 이동 후 재생성

## Phase 1: 데이터 수집 (병렬)

3개 에이전트를 **병렬 호출**:

- `sales-tracker` (period=weekly, 대상 주 7일 파싱)
  - 일별 매출도 함께 수집 (요일 패턴용)
- `expense-manager` (대상 월 지출 집계 — 주 비례 배분)
- `inventory-planner` (현재 스냅샷 + 발주 경고)

각자 `_workspace/`에 JSON 저장.

## Phase 2: 종합 리포트 생성

`weekly-reporter` 에이전트 호출:
- 입력: 위 3개 JSON + brand.yaml
- 출력:
  - `reports/weekly/week_{YYYY-WW}.md`
  - `reports/weekly/week_{YYYY-WW}.html` (brand 컬러 적용, 인쇄 친화)

## Phase 3: 보고

```
✅ 2026년 16주차 주간 리포트 완료
📊 총매출 3,420,000원 (전주 +8.2% ▲)
🏆 베스트: 아메리카노(ICE) 142잔
⚠ 재고 경고 2건 (우유·원두)
📁 reports/weekly/week_2026-16.md
📁 reports/weekly/week_2026-16.html
```

## 에러 핸들링

- **데이터 부족**: 7일 중 매출 엑셀이 3일 미만이면 "데이터 부족 — {N}일 반영된 부분 리포트" 경고 + 생성
- **지출 데이터 없음**: 손익 섹션을 "지출 미반영" 처리하고 나머지 진행
- **재고 상태 구식**: inventory.yaml last_updated 7일 초과 시 리포트 상단에 경고 배너

## 후속 작업

- **특정 섹션만 개선**: "베스트 메뉴 섹션 다시" → weekly-reporter에 해당 섹션만 재생성 요청
- **다른 주차와 비교**: "지난 4주 추세" → sales-tracker로 4주치 수집 후 weekly-reporter가 비교 섹션 추가

## 테스트 시나리오

### 정상 흐름
1. 일요일 저녁, 사용자: "이번 주 카페 리포트"
2. 월~일 7일치 sales + 월 expense + 현재 inventory 수집
3. weekly-reporter가 종합 → Markdown + HTML 2개 파일 생성

### 에러 흐름
1. 사용자: "지난 주 주간 리포트"
2. 해당 주의 매출 엑셀이 2일치만 존재
3. "2일 데이터만 반영된 부분 리포트로 진행할까요?" 확인 후 생성
