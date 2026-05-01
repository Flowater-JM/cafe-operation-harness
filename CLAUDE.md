# cafe-operation-harness — 카페 운영 자동화 하네스

> 소규모 카페(1~3인 운영)를 위한 일일/주간 정산·재고·발주·포스터·리포트 자동화.
> SSOT(`data/facts.yaml`)를 단일 소스로 모든 산출물 자동 재생성.
> 원본: `<source-harness>` (generalized from a single-user reference)

---

## 빠른 시작

```bash
git clone https://github.com/<your-username>/cafe-operation-harness.git
cd cafe-operation-harness
$EDITOR variables.yaml          # 카페명·운영자·대시보드 URL
./install.sh
$EDITOR data/facts.yaml          # 영업시간·메뉴·가격
```

Claude Code 안에서:
```
"오늘 매출"           # cafe-daily
"이번 주 카페"        # cafe-weekly
"발주"               # cafe-order
"공지 만들어"         # cafe-poster
"카페 한바퀴"         # cafe-run (일일 풀파이프)
```

---

## 에이전트 팀 (5)

| 에이전트 | 역할 |
|---------|------|
| `sales-tracker` | POS 데이터 → 일/주/월 매출 집계 |
| `inventory-planner` | 재고 추적 + 발주 추천 (구매·판매 대조) |
| `expense-manager` | 지출(원자재·인건비·고정비) 분류·집계 |
| `weekly-reporter` | A4 1장 주간 리포트 — {{OWNER_NAMES}} 눈높이 |
| `poster-designer` | 메뉴·이벤트 포스터 + 소셜 카드 |

---

## 스킬 (5)

| 스킬 | 트리거 | 동작 |
|------|--------|------|
| `cafe-daily` | "오늘 매출", "일일 정산" | 일일 매출 + 재고 알람 |
| `cafe-weekly` | "주간 리포트", "이번 주 카페" | A4 1장 운영 리포트 |
| `cafe-order` | "발주", "재고 확인" | 발주 추천 |
| `cafe-poster` | "공지 만들어", "포스터", "메뉴판" | 시각 자료 생성 |
| `cafe-run` | "카페 한바퀴", "마감 정산" | 일일 풀파이프 |

---

## SSOT 시스템

```
data/facts.yaml         ← 단일 진실 소스 (사용자가 직접 편집)
   ↓
모든 산출물 자동 재생성
   - dashboard/* (배포 시점에 임베드)
   - .claude/agents/*.md (예시 값 표시 시 참조)
   - 포스터·리포트
```

**editor 절대 금지:** 카페 정보를 facts.yaml 외에 하드코딩하지 말 것. 변경은 한 곳에서만.

---

## 디렉토리 구조

```
cafe-operation-harness/
├── CLAUDE.md
├── README.md
├── variables.yaml
├── install.sh
├── .env.example
├── LICENSE                    ← MIT
├── CHANGELOG.md
├── .claude/
│   ├── agents/  (5)
│   └── skills/  (5)
├── data/
│   ├── _FACTS_SOURCE_POLICY.md
│   ├── facts.yaml.template     ← 사용자가 채움
│   ├── menu.yaml.template
│   ├── inventory.yaml.template
│   ├── purchases/              ← .gitignore (영수증 이미지·매입 데이터)
│   ├── sales/                  ← .gitignore (POS 매출 데이터)
│   └── pos_screenshots/        ← .gitignore
└── dashboard/                  ← (선택) Netlify 배포 골격
```

---

## 외부 인프라

### 대시보드 (선택)
`{{DASHBOARD_URL}}` — Netlify 무료 호스팅 권장. `variables.yaml`에서 URL·siteId 설정.

### POS 통합 (선택)
지원 (각각 파서 모듈):
- `manual` — 엑셀 수기 업로드
- `toss` — KR (locale-specific POS export) (.xlsx)
- `square` — Square Online API (skeleton)
- `clover` — Clover REST API (skeleton)

다른 POS 시스템 추가 환영 (PR).

---

## 라이선스

MIT — 자유롭게 포크·수정·재배포.

## 출처

- 원본: `<source-harness>` 운영 사례 (장기 운영 검증)
- 추출 도구: `harness-genericizer` (reference extraction case, 가장 어려운 case)
- —

### 추출 시 처리한 6가지 새 패턴
1. **실데이터 완전 분리** — `data/` 전체 .gitignore + .template만 커밋
2. **친밀한 운영자 맥락** (`<owner-A·owner-B>`) → `{{OWNER_PRIMARY/SECONDARY}}`
3. **외부 인프라 식별자** (Netlify siteId) → variables 변수
4. **사고 후 학습 규칙** ("재발 금지" 메시지) → 일반 가드 패턴으로 추상화
5. **POS·공급사 고유 식별자** → `<supplier-X>` 가상화 + POS_SYSTEM 어댑터 패턴
6. **SSOT 정책 자체** → 골격(.template)으로만 배포, 사용자가 채우게
