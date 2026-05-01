# Cafe Operation Harness

![cover](assets/cover.svg)


> 소규모 카페 운영자를 위한 일일·주간 정산 + 재고 + 발주 + 포스터 자동화. 5 에이전트 + 5 스킬로 운영자 시간을 주당 5+시간 절약.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Made with Claude Code](https://img.shields.io/badge/Made_with-Claude_Code-D97757)](https://claude.com/claude-code)

## 누구한테 좋은가

- ✅ **1~3인 운영 카페** — 사장님이 직접 정산·재고·SNS 다 하는 규모
- ✅ **POS는 있는데 분석이 어려운** — <region-POS>·Square 등에서 엑셀 받아도 보기만 하는 사람
- ⚠️ **체인점·대형** — 이 하네스는 *수기 데이터 + 가벼운 자동화* 위주. 본격 ERP 필요시 부적합

## 빠른 시작

```bash
git clone https://github.com/<your-username>/cafe-operation-harness.git
cd cafe-operation-harness
$EDITOR variables.yaml      # 카페명·운영자·POS 종류
./install.sh
$EDITOR data/facts.yaml      # 영업시간·메뉴·가격 (단일 소스)
```

Claude Code 안에서:

| 트리거 | 동작 |
|--------|------|
| `"오늘 매출"` | 일일 매출 + 재고 알람 |
| `"주간 리포트"` | A4 1장 운영 리포트 |
| `"발주"` | 재고 부족 + 발주 추천 |
| `"공지 만들어"` | 포스터 + 소셜 카드 |
| `"카페 한바퀴"` | 일일 풀파이프 (위 4개 순차 실행) |

## SSOT 시스템

`data/facts.yaml`만 수정하면 모든 산출물 자동 재생성. 카페 정보 박제는 이 파일 한 곳에서만.

```yaml
cafe:
  official_name: "Your Cafe"
  hours:
    weekday: "08:00 - 21:00"
  signature_menu:
    - name: "House Blend"
      price: 4500
```

## POS 시스템 어댑터

기본 지원: `manual` (엑셀 수기), `toss`, `square`(skeleton), `clover`(skeleton). PR로 다른 POS 추가 환영.

## 라이선스

MIT — 자유롭게 포크·수정·재배포.

## 출처

이 하네스는 **harness-genericizer** 시범 추출의 네 번째 결과물이다. 가장 어려운 케이스 — 운영 데이터·외부 인프라·친밀한 운영자 맥락이 박혀있던 단일 사용자용 하네스를 일반 카페 운영자가 쓸 수 있게 변환.

—
