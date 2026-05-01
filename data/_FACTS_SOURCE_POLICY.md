# Single Source of Truth 정책

## 원칙

`data/facts.yaml` 은 카페의 **확정된 사실**의 유일한 기준이다. 다른 모든 산출물(포스터·리포트·대시보드·에이전트 응답)은 이 파일을 참조한다.

## 변경 시 흐름

```
data/facts.yaml 수정
   ↓
의존 산출물 자동 재생성:
   - dashboard/* (배포 시점에 facts.yaml 임베드)
   - .claude/agents/*.md (예시 값 표시 시 facts.yaml 참조)
   - designs/poster/* (포스터 본문·해시태그)
   - reports/yoy_*.{md,html}
```

## 직접 편집 금지 영역

다음 정보는 facts.yaml에서만 편집:
- 카페 상호·주소·연락처
- 영업시간
- 메뉴·가격 (또는 menu.yaml에 위임)
- 타겟 고객
- 운영자 정보

다른 곳(에이전트·스킬·포스터)에 같은 정보를 박지 말 것.
