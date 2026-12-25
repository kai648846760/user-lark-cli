#!/bin/sh
# 安装、更新或卸载 user-lark-cli（macOS / Linux）。不需要先装别的东西，也不需要 sudo。
#
#   安装或更新：curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh | bash
#   卸载：      curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh | bash -s -- --uninstall
#
# 只改动这些：~/.user-lark-cli（程序和登录数据）、~/.local/bin/user-lark-cli（指向程序的链接）、shell 配置里的一小段 PATH 设置、
# 后台保活任务（macOS）。选项见 --help。逻辑都在函数里，最后一行才开始执行：下载中断时不会只执行半截。
set -eu

usage() {
  cat <<'EOF'
安装、更新或卸载 user-lark-cli。

  curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh | bash
  curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh | bash -s -- [选项]

选项：
  --version X.Y.Z   安装指定版本（默认最新版）
  --bin-dir DIR     命令放在哪个目录（默认 ~/.local/bin；已经装过的沿用原来的目录）
  --no-login        装完不显示登录二维码
  --no-keepalive    不安装后台保活任务
  --no-path         不改 shell 配置
  --adopt DIR       把 DIR 里源码版（git clone 安装的）的登录搬过来；默认会自动找到旧版，不用写
  --uninstall       卸载（登录数据保留）
  -h, --help        显示本帮助
EOF
}

RELEASES="${ULC_RELEASES:-https://github.com/kai648846760/user-lark-cli/releases}"
RELEASES="${RELEASES%/}"
MARK_BEGIN='# >>> user-lark-cli >>>'
MARK_END='# <<< user-lark-cli <<<'

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then B=$(printf '\033[1m') G=$(printf '\033[32m') Y=$(printf '\033[33m') R=$(printf '\033[31m') N=$(printf '\033[0m'); else B='' G='' Y='' R='' N=''; fi
say()  { printf '%s%s%s\n' "$B" "$1" "$N"; }
ok()   { printf '  %s✓%s %s\n' "$G" "$N" "$1"; }
warn() { printf '  %s!%s %s\n' "$Y" "$N" "$1"; }
die()  { printf '  %s✗%s %s\n' "$R" "$N" "$1" >&2; exit 1; }
tilde() { case "$1" in "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;; *) printf '%s' "$1" ;; esac; }

# TARGET: which build this machine needs.
detect_target() {
  os=$(uname -s) arch=$(uname -m)
  case "$os" in
    Darwin)
      os=darwin
      # a terminal under Rosetta says x86_64 on an Apple silicon Mac
      if [ "$arch" = x86_64 ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ]; then arch=arm64; fi
      v=$(sw_vers -productVersion 2>/dev/null || echo 99)
      if [ "${v%%.*}" -lt 13 ]; then die "需要 macOS 13 或更新的系统，这台是 macOS ${v}"; fi
      ;;
    Linux)
      os=linux
      if [ ! -e /lib64/ld-linux-x86-64.so.2 ] && [ ! -e /lib/ld-linux-aarch64.so.1 ]; then die "这个 Linux 系统没有 glibc（例如 Alpine），暂不支持"; fi
      ;;
    MINGW* | MSYS* | CYGWIN*) die "Windows 请在 WSL 里安装：先在 PowerShell 里运行 wsl --install，再到 WSL 的终端里执行同一条命令" ;;
    *) die "不支持的系统：${os}（支持 macOS 和 Linux）" ;;
  esac
  case "$arch" in
    arm64 | aarch64) arch=arm64 ;;
    x86_64 | amd64) arch=x64 ;;
    *) die "不支持的处理器：${arch}（支持 x64 和 arm64）" ;;
  esac
  TARGET="${os}-${arch}"
}

# download URL FILE ATTEMPTS: a broken connection is resumed; one that receives nothing for 30 seconds is given up and tried again.
download() {
  if [ -t 2 ] && [ "$3" -gt 3 ]; then bar=--progress-bar; else bar=-sS; fi
  n=1
  while :; do
    rc=0
    curl -fL "$bar" --connect-timeout 20 --speed-limit 1 --speed-time 30 -C - -o "$2" "$1" || rc=$?
    if [ "$rc" = 0 ]; then return 0; fi
    if [ "$n" -ge "$3" ]; then return 1; fi
    case "$rc" in 22 | 33 | 36) rm -f "$2" ;; esac # refused, or the server cannot resume: from the start
    n=$((n + 1))
    sleep 2
  done
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d ' ' -f 1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d ' ' -f 1
  else openssl dgst -sha256 "$1" | sed 's/^.*= *//'; fi
}

# A folder with the source version: a git clone, which keeps its logins inside. A clone that was pulled or reset by hand to what is published
# now has lost the program, but not the logins.
is_source() {
  if [ -f "$1/lib/keepalive.js" ]; then return 0; fi
  if [ ! -e "$1/.git" ]; then return 1; fi
  [ -e "$1/user-lark-cli" ] || [ -e "$1/.lark_cookie" ] || [ -d "$1/.lark_profiles" ]
}
origin_of() { sed -n 's/^[[:space:]]*url = //p' "$1/.git/config" 2>/dev/null | head -n 1; }
from_public() { case "$(origin_of "$1")" in *kai648846760/user-lark-cli | *kai648846760/user-lark-cli.git) return 0 ;; *) return 1 ;; esac; }

# Where things are: APP (program and logins), EXE (the program), BIN_DIR and LINK (the command), OLD (source version to take over).
locate() {
  APP="${ULC_HOME:-$HOME/.user-lark-cli}"
  EXE="$APP/bin/user-lark-cli"
  if [ -z "$BIN_DIR" ]; then
    BIN_DIR="$HOME/.local/bin"
    found=$(command -v user-lark-cli 2>/dev/null || true)
    case "$found" in /*) if [ -L "$found" ] && [ -w "$(dirname "$found")" ]; then BIN_DIR=$(dirname "$found"); fi ;; esac
  fi
  case "$BIN_DIR" in
    /*) ;;
    *) BIN_DIR="$(pwd)/$BIN_DIR" ;;
  esac
  case "$BIN_DIR" in *[\"\$\`\\:]*) die "目录名里有特殊字符，不能用：${BIN_DIR}" ;; esac
  LINK="$BIN_DIR/user-lark-cli"
  if [ -e "$LINK" ] && [ ! -L "$LINK" ]; then die "$(tilde "$LINK") 已经存在，而且不是本工具建的链接，没有改动。请先移走它，或用 --bin-dir 换个目录"; fi
  if [ -n "$OLD" ]; then return 0; fi
  points_to=''
  if [ -L "$LINK" ]; then points_to=$(readlink "$LINK"); fi
  case "$points_to" in
    '' | "$EXE") ;;
    /*) if is_source "$(dirname "$points_to")"; then OLD=$(dirname "$points_to"); fi ;;
  esac
  if [ -z "$OLD" ] && [ ! -e "$EXE" ] && is_source "$HOME/user-lark-cli" && from_public "$HOME/user-lark-cli"; then OLD="$HOME/user-lark-cli"; fi
  if [ -n "$OLD" ] && [ -e "$OLD/.git" ] && ! from_public "$OLD"; then
    die "user-lark-cli 命令指向源码目录 $(tilde "$OLD")，没有改动任何东西。更新它：user-lark-cli update；要换成这里的版本（登录会一起搬过来）：加选项 --adopt \"$OLD\""
  fi
}

# The program: the newest release (or VERSION) into EXE, unless that is what is there already.
install_program() {
  if [ ! -d "$APP" ]; then mkdir -p "$APP"; chmod 700 "$APP"; fi
  TMP=$(mktemp -d "$APP/.install-XXXXXX")
  if [ -n "$VERSION" ]; then from="$RELEASES/download/v$VERSION"; else from="$RELEASES/latest/download"; fi
  if ! download "$from/SHA256SUMS" "$TMP/SHA256SUMS" 3; then
    if [ -n "$VERSION" ]; then die "没有找到版本 ${VERSION}，或者连不上 GitHub"; fi
    die "连不上 GitHub，没有改动任何东西。稍后重试；需要代理的话先运行 export https_proxy=http://127.0.0.1:端口"
  fi
  line=$(grep -E "  user-lark-cli-[0-9.]+-${TARGET}\.tar\.[gx]z\$" "$TMP/SHA256SUMS" | head -n 1 || true)
  if [ -z "$line" ]; then die "这个版本没有适合 ${TARGET} 的程序"; fi
  sum=${line%% *} name=${line##* }
  new=${name#user-lark-cli-} new=${new%%-*}
  have=$("$EXE" --version 2>/dev/null | sed -n 's/^user-lark-cli version //p' || true)
  if [ "$have" = "$new" ]; then ok "已经是最新版 ${new}"; return 0; fi

  say "下载 user-lark-cli ${new}（${TARGET}）…"
  if ! download "$RELEASES/download/v$new/$name" "$TMP/$name" 6; then die "下载没有完成，没有改动任何东西；重跑同一条命令即可"; fi
  if [ "$(sha256 "$TMP/$name")" != "$sum" ]; then die "下载的文件校验不一致（可能损坏），没有改动任何东西；重跑同一条命令即可"; fi
  mkdir "$TMP/new"
  # macOS: its own tar, which can unpack .xz by itself
  if [ -x /usr/bin/tar ]; then /usr/bin/tar -xf "$TMP/$name" -C "$TMP/new"; else tar -xf "$TMP/$name" -C "$TMP/new"; fi
  said=$("$TMP/new/user-lark-cli" --version 2>"$TMP/err" || true)
  if [ "$said" != "user-lark-cli version $new" ]; then die "下载的程序在这台机器上运行不了，没有改动任何东西：$(head -n 3 "$TMP/err")"; fi
  mkdir -p "$APP/bin"
  mv -f "$TMP/new/user-lark-cli" "$EXE" # a rename: commands that are running keep the old file
  for f in LICENSE THIRD_PARTY_NOTICES.txt; do if [ -f "$TMP/new/$f" ]; then mv -f "$TMP/new/$f" "$APP/$f"; fi; done
  if [ -n "$have" ]; then ok "已更新：${have} → ${new}"; else ok "已安装 ${new}：$(tilde "$EXE")"; fi
}

# The files the login shell reads at its start.
shell_name() {
  s="${SHELL:-}"
  if [ -z "$s" ] && command -v getent >/dev/null 2>&1; then s=$(getent passwd "$(id -un)" | cut -d : -f 7 || true); fi
  if [ -z "$s" ]; then if [ "$(uname -s)" = Darwin ]; then s=zsh; else s=bash; fi; fi
  printf '%s' "${s##*/}"
}
FISH_FILE="${XDG_CONFIG_HOME:-${HOME:-}/.config}/fish/conf.d/user-lark-cli.fish"
rc_files() {
  case "$(shell_name)" in
    zsh) echo "${ZDOTDIR:-$HOME}/.zshrc" ;;
    bash)
      echo "$HOME/.bashrc"
      for f in .bash_profile .bash_login .profile; do if [ -e "$HOME/$f" ]; then echo "$HOME/$f"; return 0; fi; done
      if [ "$(uname -s)" = Darwin ]; then echo "$HOME/.bash_profile"; else echo "$HOME/.profile"; fi
      ;;
    fish) echo "$FISH_FILE" ;;
    *) echo "$HOME/.profile" ;;
  esac
}
in_path() { case ":$PATH:" in *":$BIN_DIR:"*) return 0 ;; *) return 1 ;; esac; }

# New terminals find the command: a marked block at the end of the shell's configuration. Nothing is added when it is there already, or
# when the configuration itself puts BIN_DIR on the PATH (being on this terminal's PATH alone can come from the program it runs in).
setup_path() {
  case "$BIN_DIR" in "$HOME"/*) dir="\$HOME/${BIN_DIR#"$HOME"/}" ;; *) dir="$BIN_DIR" ;; esac
  if in_path; then
    while read -r f; do
      if [ -f "$f" ] && grep -v '^[[:space:]]*#' "$f" | grep -qF "${dir#\$HOME}"; then return 0; fi
    done <<EOF
$(rc_files)
EOF
  fi
  posix="case \":\$PATH:\" in *\":$dir:\"*) ;; *) export PATH=\"$dir:\$PATH\" ;; esac"
  fish="contains \"$dir\" \$PATH; or set -gx PATH \"$dir\" \$PATH"
  while read -r f; do
    if [ -f "$f" ] && grep -qF "$MARK_BEGIN" "$f"; then continue; fi
    if [ "$f" = "$FISH_FILE" ]; then text="$fish"; else text="$posix"; fi
    if ! mkdir -p "$(dirname "$f")" 2>/dev/null || ! { : >>"$f"; } 2>/dev/null; then
      warn "写不了 $(tilde "$f")，请自己加上这一行，然后重开终端："
      printf '      %s\n' "$text"
      continue
    fi
    if [ -s "$f" ] && [ -n "$(tail -c 1 "$f")" ]; then echo >>"$f"; fi
    printf '%s\n' "$MARK_BEGIN" "$text" "$MARK_END" >>"$f"
    ok "已把 $(tilde "$BIN_DIR") 加进 PATH（写在 $(tilde "$f")）"
  done <<EOF
$(rc_files)
EOF
}

remove_path() {
  for f in "${ZDOTDIR:-$HOME}/.zshrc" "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile" "$FISH_FILE"; do
    if [ ! -f "$f" ] || ! grep -qF "$MARK_BEGIN" "$f"; then continue; fi
    kept=$(mktemp)
    sed "/^$MARK_BEGIN\$/,/^$MARK_END\$/d" "$f" >"$kept"
    # written into the file, not moved over it: it may be a link into someone's dotfiles
    if [ -s "$kept" ] || [ "$f" != "$FISH_FILE" ]; then cat "$kept" >"$f"; else rm -f "$f"; fi
    rm -f "$kept"
    ok "已从 $(tilde "$f") 去掉 PATH 设置"
  done
}

# Is someone at the keyboard, in a shell they type in? A script (sh setup.sh) or an AI agent (bash -c "…") must not be left waiting for a QR
# code to be scanned, or in a new shell.
interactive() {
  if [ ! -t 1 ] || [ -n "${CI:-}" ]; then return 1; fi
  if ! { : </dev/tty; } 2>/dev/null; then return 1; fi
  parent=$(ps -o args= -p "$PPID" 2>/dev/null || true)
  set -f
  # shellcheck disable=SC2086
  set -- $parent
  set +f
  if [ $# = 0 ]; then return 1; fi
  p=${1#-}
  case "${p##*/}" in sh | bash | zsh | fish | ksh | dash | tcsh | csh | nu | elvish | xonsh) ;; *) return 1 ;; esac
  shift
  for w in "$@"; do
    case "$w" in
      --init-file | --rcfile | --init-command | -C) return 0 ;; # an editor's terminal; what follows is its own settings
      --*) ;;
      -*c*) return 1 ;;
      -*) ;;
      *) return 1 ;; # a script
    esac
  done
  return 0
}

cleanup() { if [ -n "$TMP" ]; then rm -rf "$TMP"; TMP=''; fi; }

install() {
  for tool in curl tar gzip; do command -v "$tool" >/dev/null 2>&1 || die "需要 ${tool}，请先用系统的包管理器安装它"; done
  detect_target
  locate
  install_program

  # Logins of the source version and the keepalive jobs. Before the command changes: if this fails, the old version is still the one in use.
  set -- __setup
  if [ -n "$OLD" ]; then set -- "$@" --adopt "$OLD"; fi
  if [ "$KEEPALIVE" = 0 ]; then set -- "$@" --no-keepalive; fi
  "$EXE" "$@" </dev/null || die "没有装完（原因见上面）；重跑同一条命令即可"

  mkdir -p "$BIN_DIR"
  if [ "$(readlink "$LINK" 2>/dev/null || true)" != "$EXE" ]; then
    ln -sfn "$EXE" "$LINK"
    ok "命令：$(tilde "$LINK")"
  fi
  # The source version's own `update` came here half-way (package.json) and goes on with these two files, which are not in that folder any
  # more: stand-ins that hand over to the program just installed.
  if [ -n "$OLD" ] && [ -d "$OLD/.git" ] && [ ! -e "$OLD/user-lark-cli" ]; then
    mkdir -p "$OLD/lib"
    printf '%s\n' '#!/usr/bin/env bun' '// 这个目录不再使用，可以删除：user-lark-cli 现在是一个独立的程序。' \
      "process.exit(Bun.spawnSync([\"$EXE\", ...process.argv.slice(2)], { stdio: [\"inherit\", \"inherit\", \"inherit\"] }).exitCode ?? 1);" >"$OLD/user-lark-cli"
    chmod +x "$OLD/user-lark-cli"
    echo 'export const installLines = () => [];' >"$OLD/lib/keepalive.js"
  fi
  if [ "$SHELL_CONFIG" = 1 ]; then setup_path; fi
  cleanup

  at_keyboard=0
  if interactive; then at_keyboard=1; fi
  if [ ! -s "$APP/.lark_cookie" ]; then
    if [ "$LOGIN" = 1 ] && [ "$at_keyboard" = 1 ]; then
      echo
      say "最后一步：用手机 Lark 扫下面的二维码登录（只需这一次；暂时不登录就按 Ctrl+C）"
      trap : INT # Ctrl+C ends the login, not this script
      if [ "$KEEPALIVE" = 0 ]; then set -- --no-keepalive; else set --; fi
      "$EXE" auth login "$@" </dev/tty || true
      trap 'exit 130' INT
    fi
    if [ ! -s "$APP/.lark_cookie" ]; then echo; say "装好了。还没有登录，登录请运行：user-lark-cli auth login"; fi
  fi
  if [ -s "$APP/.lark_cookie" ]; then echo; say "装好了，可以用了。例如：user-lark-cli whoami　　全部命令：user-lark-cli help"; fi

  if in_path; then return 0; fi
  if [ "$at_keyboard" = 1 ] && [ "$SHELL_CONFIG" = 1 ]; then
    # this terminal does not have the new PATH yet: go on in a new shell, which has
    sh_path="${SHELL:-}"
    if [ -x "$sh_path" ]; then exec "$sh_path" -l </dev/tty; fi
  fi
  echo "新开的终端里可以直接用 user-lark-cli；当前终端要马上用，先运行：export PATH=\"$BIN_DIR:\$PATH\""
}

uninstall() {
  locate
  if [ ! -e "$EXE" ] && [ -n "$OLD" ]; then die "装的是源码版（$(tilde "$OLD")），请在那个目录里运行 ./install.sh --uninstall"; fi
  if [ -x "$EXE" ]; then "$EXE" __setup --uninstall </dev/null || warn "后台保活任务没有清理干净"; else warn "没有找到装好的程序（$(tilde "$EXE")）"; fi
  if [ -L "$LINK" ] && [ "$(readlink "$LINK")" = "$EXE" ]; then rm -f "$LINK"; ok "已删除 $(tilde "$LINK")"; fi
  remove_path
  rm -f "$EXE" "$APP/LICENSE" "$APP/THIRD_PARTY_NOTICES.txt"
  rmdir "$APP/bin" 2>/dev/null || true
  # The record of the daily look-up of the newest version goes with the program. The program removed it, but a look-up that a command
  # started just before can still be under way and write it again: until the folder is gone (it never makes the folder).
  for _ in 1 2 3; do
    rm -f "$APP/update-check.json" "$APP"/update-check.json.*.tmp
    if rmdir "$APP" 2>/dev/null; then break; fi
  done
  echo
  if [ -d "$APP" ]; then say "已卸载。登录数据还在 $(tilde "$APP")，不再需要就删掉它：rm -rf \"$APP\""; else say "已卸载。"; fi
}

main() {
  VERSION='' BIN_DIR="${BIN_DIR:-}" OLD='' LOGIN=1 KEEPALIVE=1 SHELL_CONFIG=1 MODE=install TMP=''
  if [ "${LARK_NO_KEEPALIVE:-}" = 1 ]; then KEEPALIVE=0; fi
  while [ $# -gt 0 ]; do
    case "$1" in
      --version | --bin-dir | --adopt)
        if [ $# -lt 2 ] || [ -z "$2" ]; then die "$1 后面要跟一个值（见 --help）"; fi
        case "$1" in
          --version) VERSION="${2#v}" ;;
          --bin-dir) BIN_DIR="$2" ;;
          --adopt) OLD=$(cd "$2" 2>/dev/null && pwd -P) || die "没有这个目录：$2" ;;
        esac
        shift
        ;;
      --no-login) LOGIN=0 ;;
      --no-keepalive) KEEPALIVE=0 ;;
      --no-path) SHELL_CONFIG=0 ;;
      --uninstall) MODE=uninstall ;;
      -h | --help) usage; exit 0 ;;
      *) die "未知选项 $1（见 --help）" ;;
    esac
    shift
  done
  if [ -z "${HOME:-}" ] || [ ! -d "$HOME" ]; then die "环境变量 HOME 没有设置或不是目录"; fi
  if [ "$(id -u)" = 0 ] && [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then die "不要加 sudo：直接运行就行，它只装在你自己的目录里"; fi
  trap cleanup EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  "$MODE"
}

main "$@"
