#!/usr/bin/env bash
# 将 17 个 Windows 字体打包为可复现的 win_fonts.tar.xz（内含 SHA256SUMS），供 install_fonts.sh 使用。
# 相同输入与工具版本下产物字节一致；自检通过后才原子替换目标归档。
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SKILL_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
OUT="$SKILL_DIR/fonts/win_fonts.tar.xz"
SRC_DIR="/mnt/c/Windows/Fonts"

FONT_FILES=(
  simsun.ttc simkai.ttf simfang.ttf msyh.ttc msyhbd.ttc
  times.ttf timesbd.ttf timesi.ttf timesbi.ttf
  arial.ttf arialbd.ttf ariali.ttf arialbi.ttf
  calibri.ttf calibrib.ttf calibrii.ttf calibriz.ttf
)

usage() {
  cat <<'EOF'
用法: pack_fonts.sh [选项]

把 17 个指定 Windows 字体与自动生成的 SHA256SUMS 打包成可复现的 fonts/win_fonts.tar.xz。

选项:
  --src <dir>   字体源目录（默认 /mnt/c/Windows/Fonts）
  -h, --help    显示本帮助
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --src) [ "$#" -ge 2 ] || { echo "错误: --src 需要参数" >&2; exit 2; }; SRC_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "错误: 未知参数 $1" >&2; usage >&2; exit 2 ;;
  esac
done

command -v tar >/dev/null 2>&1 || { echo "错误: 未找到 tar。" >&2; exit 1; }
command -v xz >/dev/null 2>&1 || { echo "错误: 未找到 xz，请先安装 xz（如 sudo apt-get install xz-utils）。" >&2; exit 1; }
[ -d "$SRC_DIR" ] || { echo "错误: 字体源目录不存在: $SRC_DIR" >&2; exit 1; }

for f in "${FONT_FILES[@]}"; do
  [ -f "$SRC_DIR/$f" ] || { echo "错误: 源目录缺少字体文件 $SRC_DIR/$f" >&2; exit 1; }
done

STAGE_DIR=""
cleanup_stage() {
  if [ -n "${STAGE_DIR:-}" ] && [ -d "$STAGE_DIR" ]; then
    rm -rf -- "$STAGE_DIR"
  fi
}
trap cleanup_stage EXIT

STAGE_DIR=$(mktemp -d "${TMPDIR:-/tmp}/pack-win-fonts.XXXXXX")
mkdir -p "$STAGE_DIR/src" "$STAGE_DIR/verify" "$STAGE_DIR/out"

for f in "${FONT_FILES[@]}"; do
  install -m 644 "$SRC_DIR/$f" "$STAGE_DIR/src/$f"
done
(cd "$STAGE_DIR/src" && sha256sum "${FONT_FILES[@]}" > SHA256SUMS && sha256sum -c --quiet SHA256SUMS)

(cd "$STAGE_DIR/src" && tar --sort=name --format=gnu --mtime='UTC 2020-01-01' --owner=0 --group=0 --numeric-owner \
  -cf - "${FONT_FILES[@]}" SHA256SUMS) | xz -6 -T1 -c > "$STAGE_DIR/out/win_fonts.tar.xz"

tar -xJf "$STAGE_DIR/out/win_fonts.tar.xz" -C "$STAGE_DIR/verify"
(cd "$STAGE_DIR/verify" && sha256sum -c --quiet SHA256SUMS)

mkdir -p "$(dirname "$OUT")"
mv -f "$STAGE_DIR/out/win_fonts.tar.xz" "$OUT"
chmod 644 "$OUT"

BYTES=$(stat -c %s "$OUT")
MIB=$(awk -v b="$BYTES" 'BEGIN {printf "%.2f", b/1048576}')
echo "已生成压缩包: $OUT"
echo "大小: $BYTES 字节 ($MIB MiB)"
sha256sum "$OUT"
