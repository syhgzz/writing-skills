#!/usr/bin/env bash
# 一键重建 WPS RPC 隔离环境：隔离 HOME + venv + Qt 动态库。
# 幂等：已存在的步骤自动跳过。不 sudo，不写入系统目录，不碰日常 ~/.config/Kingsoft。
set -euo pipefail

VENV=/tmp/zj-docx-qa-venv
LIBS=/tmp/zj-docx-qa-libs
PKGDIR=/tmp/zj-docx-qa-packages
HOME_DIR=/tmp/zj-wps-rpc-home
CONF="$HOME_DIR/.config/Kingsoft/Office.conf"

step() { printf '\n==> %s\n' "$*"; }

step "隔离 HOME 与 Office.conf"
mkdir -p "$HOME_DIR/.config/Kingsoft"
if [ -f "$CONF" ]; then
  echo "已存在，跳过: $CONF"
else
  cat > "$CONF" <<'EOF'
[6.0]
wpsoffice\Application%20Settings\AppComponentMode=prome_independ
wpsoffice\Application%20Settings\AppComponentModeInstall=prome_independ
common\AcceptedEULA=true
common\do_not_detect_file_association_while_startup=true
EOF
  echo "已写入: $CONF"
fi

step "Python venv ($VENV)"
if [ -x "$VENV/bin/python" ]; then
  echo "已存在，跳过"
else
  uv venv --python 3.13 "$VENV"
  uv pip install --python "$VENV/bin/python" pypdf pillow pywpsrpc
fi

step "Qt 动态库 ($LIBS)"
if [ -e "$LIBS/usr/lib/x86_64-linux-gnu/libQt5Core.so.5" ]; then
  echo "已存在，跳过"
else
  mkdir -p "$PKGDIR" "$LIBS"
  cd "$PKGDIR"
  apt-get download \
    libqt5core5t64 libqt5gui5t64 libqt5widgets5t64 \
    libqt5printsupport5t64 libqt5network5t64 libqt5dbus5t64 \
    libdouble-conversion3 libpcre2-16-0
  for package in ./*.deb; do
    dpkg-deb -x "$package" "$LIBS"
  done
fi

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cat <<EOF

环境就绪。只读冒烟测试（单行命令）：

  DISPLAY=:0 HOME=$HOME_DIR LD_LIBRARY_PATH=$LIBS/usr/lib/x86_64-linux-gnu $VENV/bin/python $SCRIPT_DIR/wps_rpc_smoke.py --doc /absolute/path/to/对照文件.docx
EOF
