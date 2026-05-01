---
name: cafe-run
description: {{CAFE_DISPLAY_NAME}} 운영 전체 파이프라인 오케스트레이터. "카페 전체 점검", "카페 업무 돌려", "가일 운영 돌려", "카페 한바퀴", "운영 종합 점검", "주간 풀 리포트", "카페 마감 정산" 요청 시 반드시 사용할 것. 일일 정산 → 재고 점검 → (조건부) 주간 리포트 → 이슈 기반 포스터 제안 순서로 5개 에이전트를 조율한다. 후속 요청("다시 돌려줘", "업데이트", "재실행")도 지원.
---

# cafe-run — {{CAFE_DISPLAY_NAME}} 오케스트레이터

> ⚠️ **STANDBY (2026-04-21 확정)**: 이 오케스트레이터는 **내부적으로 STANDBY 에이전트들**(sales-tracker·expense-manager·inventory-planner·weekly-reporter)을 호출합니다. 지금 실행해도 계약된 산출물(`reports/daily/*.md` 등)이 생성되지 않을 가능성 높음. 사용 전 각 에이전트 STANDBY 해제 여부를 먼저 확인. `reports/operation_audit.md` TOP #2.

## 개요

{{CAFE_DISPLAY_NAME}} 운영에서 가장 자주 하는 **"하루 마감 + 주간 종합 + 재고 점검 + 이슈 대응"** 을 한 번에 처리하는 풀 파이프라인.

## Phase 0: 실행 컨텍스트 판별

사용자 요청에서 다음을 파악:

1. **실행 스코프**:
   - "오늘 마감" → daily only
   - "주간 풀 리포트" → daily + weekly
   - "카페 한바퀴" → daily + inventory + (요일이 일요일/월요일이면 weekly)
2. **날짜 대상**:
   - 기본: 가장 최신 매출 엑셀이 있는 날짜
   - 명시: 사용자가 지정한 날짜 or 주차
3. **기존 산출물 확인**:
   - `reports/daily/{date}.md` 존재 시 → 재실행 확인
   - `_workspace/` 기존 파일은 `_workspace_prev/`로 백업

## Phase 1: 일일 정산 (항상)

→ `cafe-daily` 스킬 호출 (대상 날짜)

산출물: `reports/daily/{date}.md`, `_workspace/sales_daily_{date}.json`

## Phase 2: 지출 반영 (해당 월 신규 영수증 있을 때만)

`data/expenses/` 에 최근 수정된 파일이 있으면 `expense-manager` 호출.

산출물: `_workspace/expenses_{month}.json`

## Phase 3: 재고 점검 (항상)

→ `cafe-order` 스킬 호출

산출물: `_workspace/inventory_status_{date}.json`, `_workspace/purchase_orders_{date}/*.md`

## Phase 4: 주간 리포트 (일요일/월요일 or 명시 요청 시)

조건:
- 오늘이 일요일 22시 이후 OR 월요일 AND 주간 리포트 미생성
- OR 사용자가 "주간" 명시

→ `cafe-weekly` 스킬 호출

## Phase 5: 이슈 기반 포스터 제안 (조건부)

weekly-reporter가 "판매 저조 메뉴" 또는 "재고 경고 → 대체 메뉴 유도" 같은 액션을 제안하면,
사용자에게 **"이 주제로 <map-service> 포스트 만들까요?"** 확인 후 승인 시 `cafe-poster` 호출.

자동 실행하지 않음 — 디자인은 사용자 승인 필수.

## Phase 6: 종합 보고

```
🐙 {{CAFE_DISPLAY_NAME}} 운영 종합 점검 완료 — 2026-04-18 (금)

[일일 정산]
  매출 487,000원 (82건), 1인당 5,793원
  📁 reports/daily/2026-04-18.md

[재고 점검]
  🔴 URGENT 2건 (우유·원두)
  🟡 WARNING 3건
  📄 발주서 3장 → _workspace/purchase_orders_2026-04-18/

[주간 리포트]
  (일요일 자동 실행) or (미실행 — 요청 시 "주간 리포트" 요청)

[이슈·제안]
  - 캐모마일 티 판매 저조 → <map-service> 포스트 제안 가능
  - "포스트 만들어줘" 요청 시 cafe-poster 실행

👉 거래처 발주서는 _workspace/purchase_orders_*/ 폴더에서 복사해 보내주세요.
```

## 데이터 흐름

```
data/toss_sales/  ──→ sales-tracker ──→ _workspace/sales_*.json
data/expenses/    ──→ expense-manager ─→ _workspace/expenses_*.json
data/inventory.yaml ─┬→ inventory-planner → _workspace/inventory_*.json
                     │                    └→ _workspace/purchase_orders_*/
sales + expense + inventory ──→ weekly-reporter → reports/weekly/*.{md,html}

user request ──→ poster-designer ──→ designs/*/*.{html,png,pdf}
                    ↑ brand.yaml (자동)
                    ↑ logo (자동)
```

## 에러 핸들링

| 상황 | 처리 |
|------|------|
| 매출 엑셀 없음 | Phase 1 스킵 + 안내 메시지 + 나머지 진행 |
| 재고 yaml 구식 (7일+) | 경고 배너 + 현 상태로 진행 |
| 지출 데이터 없음 | 주간 리포트에서 손익 섹션 "미반영" 표시 |
| 에이전트 1개 실패 | 1회 재시도 → 재실패 시 해당 Phase 결과 없이 보고서 생성 (다른 Phase는 정상 진행) |
| 전체 실패 | `_workspace/` 상태 유지 + 에러 로그 출력 + 사용자에게 문제 보고 |

## 후속 작업 키워드

description에 포함된 키워드로 후속 요청 트리거:
- "다시 돌려줘" / "재실행" / "업데이트"
- "오늘 거 다시" / "주간 다시"
- "결과 개선" / "이전 결과 기반으로"

후속 실행 시 Phase 0에서 기존 산출물을 `_workspace_prev/`로 이동 후 해당 Phase만 재실행.

## 테스트 시나리오

### 정상 흐름 — 평일 마감
1. 금요일 22시, 사용자: "카페 한바퀴 돌려줘"
2. Phase 1 (daily) → Phase 3 (inventory) 수행, Phase 4는 스킵
3. 종합 보고: 일일 정산 + 재고 경고 + 발주서

### 정상 흐름 — 주간 마감
1. 일요일 22시 이후, 사용자: "주간 풀 리포트"
2. Phase 1 → 2 → 3 → 4 순차 실행
3. 종합 보고 + 주간 HTML 리포트 경로

### 에러 흐름
1. 사용자: "카페 마감"
2. `data/toss_sales/` 비어있음
3. Phase 1 스킵 + "<pos-system> 엑셀 업로드 필요" 안내 + Phase 3 재고 점검은 정상 수행
4. 부분 보고서 전달
