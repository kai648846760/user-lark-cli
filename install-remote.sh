#!/bin/sh
# 旧的安装地址，转到 install.sh。
script=$(curl -fsSL https://raw.githubusercontent.com/kai648846760/user-lark-cli/main/install.sh) || exit 1
exec sh -c "$script" sh "$@"
