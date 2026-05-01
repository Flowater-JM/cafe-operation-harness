# PUBLISH CHECKLIST

> 이 패키지를 GitHub 등 외부 공개 저장소에 올리기 전 **반드시** 점검하세요.
> 한 항목이라도 FAIL이면 publish 중단.

## 8층 보안 검사

```bash
# 이 명령어를 패키지 루트에서 실행
bash <<EOF
echo "[L1] 사용자 식별자 잔재"
grep -rn -E "이진명|leejinmyeung|1027l|1027ljm" . --include="*.md" --include="*.yaml" --include="*.py" --include="*.sh" 2>/dev/null

echo "[L2] 친밀 호칭"
grep -rn -E "어머니|이모|아버지|할머니" . --include="*.md" 2>/dev/null

echo "[L3] 한국 매체·기관 (locale/kr/ 외부)"
grep -rln -E "연합뉴스|뉴시스|조선일보" . --include="*.md" 2>/dev/null | grep -v "_data/locales/kr/"

echo "[L4] 도메인 고유어"
grep -rn -E "카페가일|cafe-gail|62ce24bb|guileless" . --include="*.md" --include="*.yaml" 2>/dev/null

echo "[L5] 이메일·전화번호"
grep -rn -E "[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}|01[0-9]-?[0-9]{3,4}-?[0-9]{4}" . --include="*.md" --include="*.yaml" 2>/dev/null | grep -vE "you@example|noreply@|<.*>|example\.com"

echo "[L6] API key·token"
grep -rn -E "sk-[a-zA-Z0-9_-]{20,}|AKIA[0-9A-Z]{16}|eyJ[A-Za-z0-9_-]{20,}\." . 2>/dev/null

echo "[L7] UUID·siteId"
grep -rn -E "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}" . --include="*.md" --include="*.yaml" 2>/dev/null

echo "[L8] 민감 파일"
find . -type f \( -name "settings.local.json" -o -name "*credentials*" -o -name ".env" -o -name "*.key" -o -name "*.pem" \) 2>/dev/null
EOF
```

**8개 검사 모두 빈 결과** → PASS.

---

## 동의 체크리스트

publish 전 본인이 직접 확인 (체크):

- [ ] 위 8층 검사 PASS
- [ ] `variables.yaml` 의 `meta.source_harness` 익명화 확인
- [ ] CHANGELOG/CLAUDE.md/README.md 의 원본 출처 언급 익명화 (`<source-harness>` 등)
- [ ] `.gitignore`에 보안 블록 (.env / *.key / settings.local.json / _install_backup_*) 포함
- [ ] `_data/locales/<code>/regions/` 의 본인 거주 지역 yaml 삭제 (있다면)
- [ ] 실데이터 폴더 (`data/`, `_archive/`, `_snapshots/`, `_workspace/`) 미커밋 확인
- [ ] LICENSE (MIT) 명시
- [ ] README의 GitHub URL placeholder (`<your-username>`) 본인 것으로 교체 후 push

## 동의 후 publish

위 8개 모두 체크되면 publish 진행. 의문이 있으면 중단.

