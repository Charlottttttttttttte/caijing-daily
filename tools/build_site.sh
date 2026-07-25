#!/bin/bash
# build_site.sh — 把 Obsidian 库里的牌组同步进课程网站并推送到 GitHub Pages
set -e
VAULT="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Charlotte/LLM-Wiki/raw/learning/财经/assets"
SITE="$HOME/kimi-projects/财经视频/lesson-site"

mkdir -p "$SITE/days"
for d in "$VAULT"/deck-day*/; do
  [ -d "$d" ] || continue
  name=$(basename "$d" | sed 's/^deck-//')
  mkdir -p "$SITE/days/$name"
  cp "$d"/page-*.png "$SITE/days/$name/" 2>/dev/null || true
done

python3 "$SITE/tools/gen_manifest.py" "$SITE"

cd "$SITE"
git add -A
if git diff --cached --quiet; then
  echo "无变化，跳过提交"
else
  git commit -m "update $(date '+%Y-%m-%d %H:%M')" -q
  git push -q
  echo "已部署: $(date '+%H:%M')"
fi
