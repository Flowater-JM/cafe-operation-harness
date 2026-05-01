---
name: cafe-daily
description: {{CAFE_DISPLAY_NAME}}의 일일 매출·지출 정산을 수행하는 스킬. "오늘 매출", "어제 매출", "일일 정산", "하루 정산", "데일리 리포트", "카페 정산" 요청 시 반드시 사용할 것. data/toss_sales/에 드롭된 <pos-system> 엑셀을 파싱하여 일별 매출 요약을 생성하고 reports/daily/에 저장한다. 후속 요청("다시 정산", "오늘 걸로 업데이트", "어제 거 수정")도 지원.
---

# cafe-daily — {{CAFE_DISPLAY_NAME}} 일일 정산

> ⚠️ **STANDBY (2026-04-21 확정)**: 이 스킬은 **실행 이력이 없습니다**. `reports/daily/` 빈 폴더 확인됨. 매출은 대시보드 `sales.html` + `data/sales.json` 이 실데이터로 직접 처리. 정기 일일 정산 요청이 유입되면 재가동 예정. `reports/operation_audit.md` TOP #2.

## Phase 0: 컨텍스트 확인

먼저 실행 모드를 결정한다:

1. 사용자가 지정한 날짜 확인 (없으면 "가장 최신" = `data/toss_sales/` 최신 파일 날짜)
2. `reports/daily/{date}.md` 존재 여부 확인
3. 모드 결정:
   - **초기 실행**: 리포트 없음 → 전체 생성
   - **부분 재실행**: 리포트 있음 + 사용자가 "다시" 요청 → 기존 파일을 `_workspace_prev/`로 이동 후 재생성
   - **증분 갱신**: 리포트 있음 + 새 엑셀 파일이 추가됨 → 기존 결과에 반영

## Phase 1: 매출 파싱

`sales-tracker` 에이전트 호출:
- 입력: `data/toss_sales/*.xlsx` 중 대상 날짜 파일
- 출력: `_workspace/sales_daily_{date}.json`
- 기간: `daily`

## Phase 2: 지출 반영 (선택)

대상 월의 `data/expenses/` 에 신규 파일이 있으면 `expense-manager` 호출:
- 출력: `_workspace/expenses_{month}.json`
- 없으면 스킵 — 일일 정산은 매출 중심이며, 지출은 주간/월간 리포트에서 정밀 반영

## Phase 3: 일일 리포트 생성

`_workspace/sales_daily_{date}.json`을 기반으로 `reports/daily/{date}.md` 생성. 다음 포맷 준수:

```markdown
# {{CAFE_DISPLAY_NAME}} 일일 정산 — 2026-04-18 (금)

## 💰 오늘의 숫자

- **총매출**: {net_sales}원 ({transaction_count}건)
- **1인당 평균**: {average_ticket}원
- **환불**: {refunds}원

## 🏆 오늘 많이 팔린 메뉴 TOP 5

| 순위 | 메뉴 | 판매량 | 매출 |
|-----|------|--------|------|
| 1 | ... | ... | ... |

## 💳 결제수단별

- 카드: {카드}원
- 현금: {현금}원
- 네이버페이: {네이버페이}원

## ⏰ 시간대별 매출

09시: ▇▇ 45,000원
10시: ▇▇▇ 62,000원
...

## ⚠ 확인 필요

{warnings + unmapped_items 리스트}
```

## Phase 4: 사용자 보고

다음 형식으로 보고:

```
✅ 2026-04-18 일일 정산 완료
📊 총매출 487,000원 (82건)
📁 reports/daily/2026-04-18.md
⚠ 확인 필요 0건
```

## 에러 핸들링

- **엑셀 파일 없음**: "data/toss_sales/에 해당 날짜 엑셀이 없습니다. <pos-system> 사장님 앱 → 매출 리포트 → 엑셀 내보내기로 파일을 받아 해당 폴더에 넣어주세요." 안내
- **날짜 모호**: 사용자가 "오늘"이라 했는데 오늘 파일 없음 → "최신 파일인 {날짜}로 진행할까요?" 확인

## 테스트 시나리오

### 정상 흐름
1. `data/toss_sales/2026-04-18.xlsx` 드롭됨
2. 사용자: "오늘 매출 정산해줘"
3. sales-tracker 파싱 → 일일 리포트 생성 → 경로 반환

### 에러 흐름
1. `data/toss_sales/` 비어있음
2. 사용자: "어제 매출"
3. "엑셀 파일이 없습니다. <pos-system> 앱에서 내려받아주세요." 안내 후 종료
