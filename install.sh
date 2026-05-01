#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VARS="$HERE/variables.yaml"

[[ ! -f "$VARS" ]] && { echo "❌ variables.yaml 없음" >&2; exit 1; }

parse() {
  python3 -c "
import yaml
with open('$VARS') as f:
    d = yaml.safe_load(f)
v = d
for k in '$1'.split('.'):
    v = v.get(k, '') if isinstance(v, dict) else ''
print(v if v else '')
"
}

CAFE_NAME="$(parse 'cafe.CAFE_NAME.value')"
[[ -z "$CAFE_NAME" ]] && { echo "❌ cafe.CAFE_NAME 필수"; exit 1; }

CAFE_DISPLAY_NAME="$(parse 'cafe.CAFE_DISPLAY_NAME.value')"; [[ -z "$CAFE_DISPLAY_NAME" ]] && CAFE_DISPLAY_NAME="$CAFE_NAME"
CAFE_LOCATION="$(parse 'cafe.CAFE_LOCATION.value')"
CAFE_PHONE="$(parse 'cafe.CAFE_PHONE.value')"
MAP_SERVICE_URL="$(parse 'cafe.MAP_SERVICE_URL.value')"
OWNER_PRIMARY="$(parse 'owners.OWNER_PRIMARY.value')"; [[ -z "$OWNER_PRIMARY" ]] && OWNER_PRIMARY="운영자"
OWNER_SECONDARY="$(parse 'owners.OWNER_SECONDARY.value')"
OWNER_NAMES="$OWNER_PRIMARY"
[[ -n "$OWNER_SECONDARY" ]] && OWNER_NAMES="$OWNER_PRIMARY·$OWNER_SECONDARY"
DASHBOARD_URL="$(parse 'infrastructure.DASHBOARD_URL.value')"
NETLIFY_SITE_ID="$(parse 'infrastructure.NETLIFY_SITE_ID.value')"
POS_SYSTEM="$(parse 'infrastructure.POS_SYSTEM.value')"; [[ -z "$POS_SYSTEM" ]] && POS_SYSTEM="manual"
CAFE_TERM="$(parse 'vocabulary.CAFE_TERM')"; [[ -z "$CAFE_TERM" ]] && CAFE_TERM="카페"
REPORT_TERM="$(parse 'vocabulary.REPORT_TERM')"; [[ -z "$REPORT_TERM" ]] && REPORT_TERM="리포트"
COUNTRY_CODE="$(parse 'locale.COUNTRY_CODE')"; [[ -z "$COUNTRY_CODE" ]] && COUNTRY_CODE="kr"
LANGUAGE="$(parse 'locale.LANGUAGE')"; [[ -z "$LANGUAGE" ]] && LANGUAGE="ko"
CURRENCY="$(parse 'locale.CURRENCY')"; [[ -z "$CURRENCY" ]] && CURRENCY="KRW"
TODAY="$(date +%Y-%m-%d)"

echo "🔍 치환:"
echo "   CAFE_NAME = $CAFE_NAME / $CAFE_DISPLAY_NAME"
echo "   OWNER_NAMES = $OWNER_NAMES"
echo "   POS_SYSTEM = $POS_SYSTEM / locale = $LANGUAGE-$COUNTRY_CODE / $CURRENCY"

BACKUP="$HERE/.install_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP"
cp -r "$HERE/.claude" "$BACKUP/" 2>/dev/null

# 모든 .md 치환
find "$HERE/.claude" -type f -name "*.md" -print0 | while IFS= read -r -d '' f; do
  sed -i \
    -e "s|{{CAFE_NAME}}|$CAFE_NAME|g" \
    -e "s|{{CAFE_DISPLAY_NAME}}|$CAFE_DISPLAY_NAME|g" \
    -e "s|{{CAFE_LOCATION}}|$CAFE_LOCATION|g" \
    -e "s|{{CAFE_PHONE}}|$CAFE_PHONE|g" \
    -e "s|{{MAP_SERVICE_URL}}|$MAP_SERVICE_URL|g" \
    -e "s|{{OWNER_PRIMARY}}|$OWNER_PRIMARY|g" \
    -e "s|{{OWNER_SECONDARY}}|$OWNER_SECONDARY|g" \
    -e "s|{{OWNER_NAMES}}|$OWNER_NAMES|g" \
    -e "s|{{DASHBOARD_URL}}|$DASHBOARD_URL|g" \
    -e "s|{{NETLIFY_SITE_ID}}|$NETLIFY_SITE_ID|g" \
    -e "s|{{POS_SYSTEM}}|$POS_SYSTEM|g" \
    -e "s|{{CAFE_TERM}}|$CAFE_TERM|g" \
    -e "s|{{REPORT_TERM}}|$REPORT_TERM|g" \
    -e "s|{{COUNTRY_CODE}}|$COUNTRY_CODE|g" \
    -e "s|{{LANGUAGE}}|$LANGUAGE|g" \
    -e "s|{{CURRENCY}}|$CURRENCY|g" \
    "$f"
done

# data/ 템플릿 → 실파일 (이미 있으면 보존)
for tpl in "$HERE/data/"*.template; do
  [[ -f "$tpl" ]] || continue
  target="${tpl%.template}"
  if [[ ! -f "$target" ]]; then
    cp "$tpl" "$target"
    sed -i \
      -e "s|{{CAFE_NAME}}|$CAFE_NAME|g" \
      -e "s|{{CAFE_DISPLAY_NAME}}|$CAFE_DISPLAY_NAME|g" \
      -e "s|{{CAFE_LOCATION}}|$CAFE_LOCATION|g" \
      -e "s|{{CAFE_PHONE}}|$CAFE_PHONE|g" \
      -e "s|{{MAP_SERVICE_URL}}|$MAP_SERVICE_URL|g" \
      -e "s|{{OWNER_PRIMARY}}|$OWNER_PRIMARY|g" \
      -e "s|{{OWNER_SECONDARY}}|$OWNER_SECONDARY|g" \
      -e "s|{{TODAY}}|$TODAY|g" \
      -e "s|{{CURRENCY}}|$CURRENCY|g" \
      -e "s|{{COUNTRY_CODE}}|$COUNTRY_CODE|g" \
      -e "s|{{LANGUAGE}}|$LANGUAGE|g" \
      "$target"
  fi
done

mkdir -p "$HERE/data/sales" "$HERE/data/purchases" "$HERE/data/pos_screenshots" "$HERE/reports" "$HERE/dashboard"

echo ""
echo "✅ 설치 완료"
echo ""
echo "다음 단계:"
echo "  1. data/facts.yaml 채우기 (영업시간·메뉴·가격 — 단일 소스)"
echo "  2. data/menu.yaml, inventory.yaml 도 채우기 (선택)"
echo "  3. Claude Code: \"카페 한바퀴\" 입력"
echo ""
echo "되돌리려면: rm -rf .claude && cp -r $BACKUP/.claude ."
