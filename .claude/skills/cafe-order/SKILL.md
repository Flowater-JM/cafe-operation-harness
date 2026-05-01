---
name: cafe-order
description: {{CAFE_DISPLAY_NAME}}의 재고 체크와 발주서 생성을 담당하는 스킬. "발주", "재고 확인", "뭐 시켜야 해", "발주서 만들어", "재고 점검", "뭐 떨어졌어", "발주 리스트" 요청 시 반드시 사용할 것. inventory.yaml과 최근 판매 데이터를 결합해 긴급 발주 품목을 식별하고 거래처별 발주서 초안을 생성한다. 후속 요청("발주 다시 확인", "재고 업데이트 후 다시")도 지원.
---

# cafe-order — {{CAFE_DISPLAY_NAME}} 재고·발주

> ⚠️ **STANDBY (2026-04-21 확정)**: 이 스킬은 **실행 이력이 없습니다**. `data/inventory.yaml` current_stock 갱신 이력 없음. {{OWNER_NAMES}} 재고 실측 데이터가 정기 유입되면 재가동. `reports/operation_audit.md` TOP #2.

## Phase 0: 컨텍스트 확인

1. `data/inventory.yaml` last_updated 확인 — 3일 초과 시 "실측 재고 갱신 필요" 경고 후 진행
2. 최근 7~14일치 `_workspace/sales_*.json` 존재 확인 — 없으면 판매 기반 소진 계산 생략 + 경고
3. `_workspace/inventory_status_*.json` 존재 시 → 기존 파일 백업 후 새로 생성

## Phase 1: 판매 데이터 확인 (선택)

최근 7일 sales JSON이 없으면 간단히 `sales-tracker`에 period=recent 요청 (지난 7일 집계).
있으면 스킵.

## Phase 2: 재고 분석 & 발주서 생성

`inventory-planner` 에이전트 호출:
- 입력: `data/inventory.yaml` + `data/menu.yaml` + 최근 7일 sales JSON
- 출력:
  - `_workspace/inventory_status_{date}.json` (상태 요약)
  - `_workspace/purchase_orders_{date}/{거래처명}.md` (거래처별 발주서)

## Phase 3: 사용자 보고

```
📦 재고 점검 완료 (2026-04-18)

🔴 URGENT (오늘 발주):
  - 우유: 2일 내 소진 예상
  - 원두: 3일 내 소진 예상

🟡 WARNING (이번 주):
  - 아이스컵: 5일 내 발주 준비
  - 바닐라시럽: 6일 내

✅ OK: 8개 품목

📄 발주서 3장 생성:
  - _workspace/purchase_orders_2026-04-18/서울우유_대리점.md
  - _workspace/purchase_orders_2026-04-18/거래_로스터리.md
  - _workspace/purchase_orders_2026-04-18/포장용품_도매.md

👉 거래처에 복사붙여넣기해서 보내주세요.
```

## Phase 4: 발주 완료 후 후속 처리 (선택)

사용자가 "발주 완료했어" 하면:
- `data/inventory.yaml`의 `last_order_date`를 오늘로 갱신
- 입고 확인 후 `current_stock`을 reorder_quantity 만큼 증가 (또는 사용자 실측값)

## 에러 핸들링

- **inventory.yaml 없거나 비어있음**: "재고 마스터가 비어있습니다. data/inventory.yaml을 먼저 채워주세요." 안내
- **supplier 미지정 품목**: 발주서 묶음에서 제외 + `unassigned` 리스트로 별도 안내
- **자체 제빙기 등 발주 불가 품목**: 자동 제외, 보고서에도 생략

## 후속 작업

- "재고 업데이트 후 다시": 사용자가 inventory.yaml current_stock을 수동 갱신하고 재요청 → 변경분 반영해 재분석
- "발주서 수량 조정": 특정 품목 수량을 사용자가 조정하면 해당 거래처 발주서 재생성

## 테스트 시나리오

### 정상 흐름
1. 사용자: "뭐 발주해야 해?"
2. inventory-planner 분석 → URGENT 2건, WARNING 3건 보고 + 발주서 3장

### 에러 흐름
1. `data/inventory.yaml`이 초기 상태 그대로 (current_stock 미갱신)
2. 경고 + 기본 reorder 판단만 수행 + "실측 수치 갱신해주세요" 안내
