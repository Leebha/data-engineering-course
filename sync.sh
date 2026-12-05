#!/usr/bin/env bash
# 把 leebha.com「数据工程专栏」的生成产物同步进本仓库并推送到 GitHub。
# 用法：bash sync.sh            正常同步推送
#      DRY_RUN=1 bash sync.sh   只更新本地，不提交不推送
set -euo pipefail

SRC="${SRC:-$HOME/Doubao/chats/23186635888588802/leebha-site/site/data-engineering}"
REPO="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO"

if [[ ! -f "$SRC/index.html" ]]; then
  echo "找不到课程产物：$SRC/index.html" >&2
  exit 1
fi

cp "$SRC/index.html" index.html
[[ -f "$SRC/progress.json" ]] && cp "$SRC/progress.json" progress.json

PUB=$(python3 -c "import json;d=json.load(open('progress.json'));print(f\"{d['published_lessons']}/{d['total_lessons']}\")" 2>/dev/null || echo "?")
echo "本地已更新：已发布 ${PUB}"

if [[ "${DRY_RUN:-0}" == "1" ]]; then
  git status --short | head -20
  echo "DRY_RUN：未提交"
  exit 0
fi

git add -A
if git diff --cached --quiet; then
  echo "无变化，跳过提交"
  exit 0
fi

git commit -q -m "同步数据工程专栏：已发布 ${PUB}（$(date +%F)）"
git push -q origin main
echo "已推送 $(git rev-parse --short HEAD)：已发布 ${PUB}"
