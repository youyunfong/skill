#!/usr/bin/env bash
# dev-onboarding 环境盘点脚本
# 目的：盘点这台电脑装了哪些语言/工具（含大致安装/更新时间）、Git/SSH 身份配置，
# 识别前任使用者留下的残留。只读不写：不安装、不修改、不输出任何凭据明文。
# 输出由模型整理成分层摘要展示，不直接贴给用户。

set -u

# 工具检测：名称 + 版本首行 + 可执行文件时间戳（安装/更新的近似值）
check_tool() {
  local label="$1" cmd="$2" verflag="${3:---version}"
  if command -v "$cmd" >/dev/null 2>&1; then
    local ver p d
    ver="$("$cmd" "$verflag" 2>&1 | head -n 1 | cut -c1-70)"
    p="$(command -v "$cmd")"
    d="$(stat -c '%y' "$p" 2>/dev/null | cut -d' ' -f1)"
    printf '  %-8s %s  |  安装/更新: %s\n' "$label" "${ver:-版本未知}" "${d:-未知}"
  fi
}

echo "== 语言与运行时 =="
check_tool node node
check_tool python python
check_tool java java -version
check_tool dotnet dotnet --version
check_tool go go version
check_tool rustc rustc
check_tool ruby ruby
check_tool php php

echo
echo "== 包管理与构建 =="
check_tool npm npm
check_tool pnpm pnpm
check_tool yarn yarn
check_tool pip pip
check_tool maven mvn -version
check_tool gradle gradle --version

echo
echo "== 其他工具 =="
check_tool git git
check_tool docker docker
# 代码托管平台 CLI（git 平台连接环节要用，盘点时就报出装没装）
for cli in gh glab; do
  if ! command -v "$cli" >/dev/null 2>&1; then
    # Git Bash 的 PATH 可能不含 CLI 安装目录（winget 装完仍找不到）
    for pfx in "/c/Program Files/GitHub CLI" "/c/Program Files/GitLab CLI"; do
      if [ -x "$pfx/$cli.exe" ]; then
        export PATH="$PATH:$pfx"
        break
      fi
    done
  fi
  check_tool "$cli" "$cli"
done

echo
echo "== Git 身份与凭据（注意是否前任账号） =="
for key in user.name user.email; do
  val="$(git config --global "$key" 2>/dev/null)"
  if [ -n "$val" ]; then
    printf '  %-12s %s\n' "$key" "$val"
  else
    printf '  %-12s 未配置\n' "$key"
  fi
done
gc="$HOME/.gitconfig"
if [ -f "$gc" ]; then
  d="$(stat -c '%y' "$gc" 2>/dev/null | cut -d' ' -f1)"
  printf '  %-12s 最后修改于 %s（账号信息最后变更时间，非登录时间）\n' 'git配置' "${d:-未知}"
fi
helper="$(git config --global credential.helper 2>/dev/null)"
if [ -n "$helper" ]; then
  printf '  %-12s %s（里面可能存着前任的登录凭据）\n' '凭据助手' "$helper"
fi
if [ -f "$HOME/.git-credentials" ]; then
  # 只提取主机名，绝不输出凭据明文
  hosts="$(sed 's|https://[^@]*@||; s|/.*||; /^$/d' "$HOME/.git-credentials" 2>/dev/null | sort -u | tr '\n' ' ')"
  printf '  %-12s ~/.git-credentials 存在，涉及主机: %s\n' '明文凭据' "${hosts:-（无法解析）}"
fi
if command -v cmdkey >/dev/null 2>&1; then
  entries="$(cmdkey /list 2>/dev/null | grep -i 'git:' || true)"
  if [ -n "$entries" ]; then
    echo "  Windows 凭据管理器中的 git 条目:"
    echo "$entries" | sed 's/.*target=/    target=/'
  else
    printf '  %-12s Windows 凭据管理器中未发现 git: 条目\n' '凭据存储'
  fi
fi

echo
echo "== SSH 密钥（~/.ssh，按时间判断是否前任生成） =="
if [ -d "$HOME/.ssh" ]; then
  found=0
  for f in "$HOME/.ssh"/*; do
    [ -f "$f" ] || continue
    d="$(stat -c '%y' "$f" 2>/dev/null | cut -d' ' -f1)"
    printf '  %-20s %s\n' "$(basename "$f")" "${d:-未知}"
    found=1
  done
  [ "$found" -eq 0 ] && printf '  （空目录）\n'
else
  printf '  ~/.ssh 目录不存在\n'
fi

echo
echo "== 环境变量 =="
for var in JAVA_HOME GOPATH ANDROID_HOME ANDROID_SDK_ROOT; do
  val="${!var:-}"
  if [ -n "$val" ]; then
    d="$(stat -c '%y' "$val" 2>/dev/null | cut -d' ' -f1)"
    printf '  %-16s %s  |  目录时间: %s\n' "$var" "$val" "${d:-未知}"
  fi
done
