#!/bin/bash
# build_site.sh — 把 Obsidian 库里的牌组同步进课程网站并推送到 GitHub Pages
# 同步时把 PNG 转成 WebP（体积约减半，网页端加载更快），并把图片清单写进每天 quiz.json 的 images 字段
set -e
VAULT="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Charlotte/LLM-Wiki/raw/learning/财经/assets"
DAILY="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Charlotte/LLM-Wiki/raw/learning/财经/daily"
SITE="$HOME/kimi-projects/财经视频/lesson-site"
FF="$HOME/kimi-projects/财经视频/tools/ffmpeg"

mkdir -p "$SITE/days"
for d in "$VAULT"/deck-day*/; do
  [ -d "$d" ] || continue
  name=$(basename "$d" | sed 's/^deck-//')          # day01 或 day01-标题
  if [[ "$name" != *-* ]]; then                      # 缺标题时从讲义文件名补齐
    note=$(ls "$DAILY"/"$name"-*.md 2>/dev/null | head -1)
    [ -n "$note" ] && name=$(basename "$note" .md)
  fi
  mkdir -p "$SITE/days/$name"
  cp "$d"/page-*.png "$SITE/days/$name/" 2>/dev/null || true
  # PNG → WebP（q85），转换成功后删 PNG
  for png in "$SITE/days/$name"/page-*.png; do
    [ -e "$png" ] || continue
    "$FF" -y -loglevel error -i "$png" -c:v libwebp -quality 85 "${png%.png}.webp" && rm "$png"
  done
  # 图片清单写进 quiz.json（保留已有 quizzes），网页端按清单加载
  python3 - "$SITE/days/$name" <<'EOF'
import json, os, sys
d = sys.argv[1]
imgs = sorted(f for f in os.listdir(d) if f.startswith('page-') and f.endswith('.webp'))
qj = os.path.join(d, 'quiz.json')
data = {}
if os.path.exists(qj):
    try:
        data = json.load(open(qj))
    except Exception:
        data = {}
if not isinstance(data, dict):
    data = {'quizzes': data}
data['images'] = imgs
json.dump(data, open(qj, 'w'), ensure_ascii=False, indent=1)
EOF
done

python3 "$SITE/tools/gen_manifest.py" "$SITE"

cd "$SITE"
git add -A
if git diff --cached --quiet; then
  echo "无变化，跳过提交"
else
  git commit -m "update $(date '+%Y-%m-%d %H:%M')" -q
  git push -q || git push -q -u origin main
  echo "已部署: $(date '+%H:%M')"
fi
