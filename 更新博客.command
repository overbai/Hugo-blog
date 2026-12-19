#!/bin/bash
cd "$(dirname "$0")" || exit 1
ERR=0

echo "==== 望川博客 · 更新 ===="

# ② 先拉取线上最新（用 merge，不用 rebase，双电脑同步更稳）
echo "① 拉取线上最新…"
if ! git pull --no-rebase --no-edit origin main; then
  echo ""
  echo "   ⚠️ 拉取时出现冲突（多半是两台电脑改了同一篇文章）"
  echo "   请手动打开冲突文件，删掉 <<<<<<< ======= >>>>>>> 标记后："
  echo "     git add <冲突文件>"
  echo "     git commit -m '解决冲突'"
  echo "     git push origin main"
  # 若合并进行到一半，给出安全退出提示，不自动 abort 以免误删
  if [ -f "$(git rev-parse --git-dir)/MERGE_HEAD" ]; then
    echo "   （当前处于合并中；想放弃本次合并可运行：git merge --abort）"
  fi
  ERR=1
fi

# ② 再检查并提交本机新文章
if [ "$ERR" = 0 ]; then
  echo ""
  echo "② 检查本机新文章…"
  if [ -z "$(git status --porcelain)" ]; then
    echo "   本机无新改动"
  else
    git status --short
    git add -A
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
