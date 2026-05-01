# Changelog

## [0.1.0] - 2026-04-30

### Initial release — harness-genericizer reference extraction case (가장 어려운 case)

원본: `<source-harness>` — 장기 실데이터 운영 사례 기반.

**시범 1·2·3차에 없던 새 처리:**

- **실데이터 완전 분리** — `data/` 전체 .gitignore + `.template` 골격만 커밋
- **친밀한 운영자 맥락 일반화** — `<owner-A·owner-B>` → `{{OWNER_PRIMARY}}/{{OWNER_SECONDARY}}/{{OWNER_NAMES}}`
- **외부 인프라 식별자** — Netlify siteId / 도메인 / POS API → variables 변수
- **POS 시스템 어댑터 패턴** — toss/square/clover/manual 선택형
- **SSOT 정책 자체** — `data/facts.yaml`을 단일 소스로, 다른 모든 산출물 위임 참조
- **사고 후 학습 규칙** — 특정 사건 기반 "재발 금지" 메시지를 일반 가드 패턴으로 추상화
- **공급사·POS 고유 ID 가상화** — `<supplier-X>` 플레이스홀더

**유지:**
- 5 에이전트 (sales-tracker · inventory-planner · expense-manager · weekly-reporter · poster-designer)
- 5 스킬 (cafe-daily / weekly / order / poster / run)
- 단일 소스(SSOT) 아키텍처
