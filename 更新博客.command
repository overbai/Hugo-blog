#!/bin/bash
cd "$(dirname "$0")" || exit 1
ERR=0

echo "==== 望川博客 · 更新 ===="

# ① 先拉取线上最新（merge，双电脑同步更稳）
echo "① 拉取线上最新…"
if ! git pull --no-rebase --no-edit origin main; then
  echo ""
  echo "   ⚠️ 拉取冲突（多半两台电脑改了同一篇文章）"
  echo "   打开冲突文件删掉 <<<<<<< ======= >>>>>>> 标记后："
  echo "     git add <冲突文件> && git commit -m '解决冲突' && git push origin main"
  if [ -f "$(git rev-parse --git-dir)/MERGE_HEAD" ]; then
    echo "   （合并中；想放弃：git merge --abort）"
  fi
  ERR=1
fi

# ② 提交本机新文章（排除 themes/neon：主题定制改动不入库，避免误报）
if [ "$ERR" = 0 ]; then
  echo ""
  echo "② 检查本机新文章…"
  CHANGES=$(git status --porcelain -- . ':(exclude)themes/neon')
  if [ -z "$CHANGES" ]; then
    echo "   本机无新改动（themes/neon 的定制改动不入库，已忽略）"
  else
    git status --short -- . ':(exclude)themes/neon'
    git add -A -- . ':(exclude)themes/neon'
    git commit -m "更新文章 $(date '+%m-%d %H:%M')" || ERR=1
  fi
fi

# ③ 同步主题
if [ "$ERR" = 0 ]; then
  echo ""
  echo "③ 同步主题…"
  if [ -f .gitmodules ]; then
    git submodule update --init --recursive || ERR=1
  fi
fi

# ④ 推送到 GitHub
if [ "$ERR" = 0 ]; then
  echo ""
  echo "④ 推送到 GitHub…"
  git push origin main || ERR=1
fi

if [ "$ERR" = 0 ]; then
  echo ""
  echo "✅ 博客更新成功！窗口即将自动关闭…"
  sleep 2
  osascript -e 'tell application "Terminal" to close (every window whose name contains "更新博客")'
else
  echo ""
  echo "⚠️ 有步骤出错，窗口保留，请看上面报错"
  read -r -p "按回车键关闭…" < /dev/tty
fi
