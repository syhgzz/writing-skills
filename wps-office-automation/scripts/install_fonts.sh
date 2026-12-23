#!/usr/bin/env bash
# 安装/卸载技能内置的 7 种 Windows 字体（fonts/win_fonts.tar.xz，17 个文件），默认操作系统路径并自检正常/粗体/斜体。
# 安装时解压到临时目录并在复制后或退出时自动清理；安装幂等；--uninstall 仅删除本脚本管理的文件且不依赖压缩包。
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SKILL_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
ARCHIVE="$SKILL_DIR/fonts/win_fonts.tar.xz"
SRC_DIR=""
STAGE_DIR=""
CONF_NAME="62-wps-office-fonts.conf"

FONT_FILES=(
  simsun.ttc simkai.ttf simfang.ttf msyh.ttc msyhbd.ttc
  times.ttf timesbd.ttf timesi.ttf timesbi.ttf
  arial.ttf arialbd.ttf ariali.ttf arialbi.ttf
  calibri.ttf calibrib.ttf calibrii.ttf calibriz.ttf
)

usage() {
  cat <<'EOF'
用法: install_fonts.sh [选项]

默认将技能 fonts/win_fonts.tar.xz 内置的 7 种 Windows 字体（宋体、楷体、微软雅黑、仿宋、Times New Roman、Arial、Calibri）
解压安装到系统路径并自动做正常/粗体/斜体/粗斜体命中自检。

选项:
  (无参数)            系统级安装到 /usr/local/share/fonts/win_fonts/，配置写到 /etc/fonts/conf.d/（需要时自动用 sudo）
  --user             用户级安装（无 sudo）到 ${XDG_DATA_HOME:-~/.local/share}/fonts/win_fonts/ 与 ${XDG_CONFIG_HOME:-~/.config}/fontconfig/conf.d/
  --dest <dir>       自定义字体安装目录（覆盖 --user/默认路径）
  --conf-dir <dir>   自定义 fontconfig 配置目录（覆盖 --user/默认路径）
  --check            只运行 fc-match 自检（只读，不解压归档、不刷新缓存）
  --uninstall        卸载本脚本管理的字体与配置（默认卸载系统级；与 --user/--dest/--conf-dir 搭配卸载对应路径）
  --dry-run          只打印计划执行的操作与路径，不修改系统
  -h, --help         显示本帮助

说明:
  - 安装需要 tar 与 xz：自动解压归档到临时目录，校验 17 个文件 SHA256 后安装，临时目录在复制后或异常退出时自动清理。
  - 系统级字体与配置对所有用户和隔离 HOME（如 /tmp/zj-wps-rpc-home）可见；--user 模式只对安装时的 HOME 可见。
  - 卸载只删除 17 个托管字体文件和 $CONF_NAME；目标目录只有在为空时才移除，目录内其他文件不动；--check 与卸载均不依赖压缩包或 xz。
  - 安装、卸载或补齐字体后，须重启自动化 WPS 实例再复核页码；运行中的 WPS 不会重扫字体。
EOF
}

MODE=install
USER_MODE=0
DRY_RUN=0
DEST_DIR=""
CONF_DIR=""

set_mode() {
  local target="$1"
  if [ "$MODE" != "install" ] && [ "$MODE" != "$target" ]; then
    echo "错误: 模式参数冲突（--check / --uninstall 只能选其一）" >&2
    exit 2
  fi
  MODE="$target"
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --user) USER_MODE=1; shift ;;
    --dest) [ "$#" -ge 2 ] || { echo "错误: --dest 需要参数" >&2; exit 2; }; DEST_DIR="$2"; shift 2 ;;
    --conf-dir) [ "$#" -ge 2 ] || { echo "错误: --conf-dir 需要参数" >&2; exit 2; }; CONF_DIR="$2"; shift 2 ;;
    --check) set_mode check; shift ;;
    --uninstall) set_mode uninstall; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "错误: 未知参数 $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ "$USER_MODE" -eq 1 ]; then
  [ -n "$DEST_DIR" ] || DEST_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/win_fonts"
  [ -n "$CONF_DIR" ] || CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/conf.d"
else
  [ -n "$DEST_DIR" ] || DEST_DIR="/usr/local/share/fonts/win_fonts"
  [ -n "$CONF_DIR" ] || CONF_DIR="/etc/fonts/conf.d"
fi

while [ "$DEST_DIR" != "/" ] && [[ "$DEST_DIR" == */ ]]; do DEST_DIR="${DEST_DIR%/}"; done
while [ "$CONF_DIR" != "/" ] && [[ "$CONF_DIR" == */ ]]; do CONF_DIR="${CONF_DIR%/}"; done

path_writable() {
  local p="$1"
  while [ ! -e "$p" ]; do
    local parent
    parent=$(dirname "$p")
    [ "$parent" != "$p" ] || break
    p="$parent"
  done
  [ -w "$p" ] && [ -x "$p" ]
}

SUDO=()
if [ "$MODE" != "check" ] && [ "$DRY_RUN" -eq 0 ] && [ "$(id -u)" -ne 0 ]; then
  if ! path_writable "$DEST_DIR" || ! path_writable "$CONF_DIR"; then
    if command -v sudo >/dev/null 2>&1; then
      SUDO=(sudo)
    else
      echo "错误: 需要写入系统目录但当前非 root 且未找到 sudo。请加 --user 或 --dest/--conf-dir 指定可写目录。" >&2
      exit 1
    fi
  fi
elif [ "$MODE" != "check" ] && [ "$DRY_RUN" -eq 1 ] && [ "$(id -u)" -ne 0 ]; then
  if ! path_writable "$DEST_DIR" || ! path_writable "$CONF_DIR"; then
    SUDO=(sudo)
  fi
fi

xml_escape() {
  printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

cleanup_stage() {
  if [ -n "${STAGE_DIR:-}" ] && [ -d "$STAGE_DIR" ]; then
    rm -rf -- "$STAGE_DIR"
  fi
}
trap cleanup_stage EXIT

prepare_src_from_archive() {
  if [ ! -f "$ARCHIVE" ]; then
    echo "错误: 缺少字体压缩包 $ARCHIVE。请确认完整拉取/拷贝了整个技能目录（含 fonts/win_fonts.tar.xz）。" >&2
    exit 1
  fi
  if ! command -v tar >/dev/null 2>&1; then
    echo "错误: 未找到 tar，无法解压字体压缩包。请先安装 tar。" >&2
    exit 1
  fi
  if ! command -v xz >/dev/null 2>&1; then
    echo "错误: 未找到 xz，无法解压 win_fonts.tar.xz，请先安装 xz（如 sudo apt-get install xz-utils）。" >&2
    exit 1
  fi
  echo "== 解压字体压缩包到临时目录 =="
  STAGE_DIR=$(mktemp -d "${TMPDIR:-/tmp}/wps-fonts.XXXXXX")
  tar -xJf "$ARCHIVE" -C "$STAGE_DIR"
  SRC_DIR="$STAGE_DIR"
}

write_fontconfig_conf() {
  local include_synthetic="$1"
  local tmp
  tmp=$(mktemp)
  {
    cat <<EOF
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <!-- Managed by wps-office-automation/scripts/install_fonts.sh -->
  <dir>$(xml_escape "$DEST_DIR")</dir>
EOF
    if [ "$include_synthetic" -eq 1 ]; then
      cat <<'EOF'
  <!-- 系统未启用 90-synthetic.conf 时，为仅有 Regular 的字体合成粗体/斜体（与上游规则等价且幂等） -->
  <match target="font">
    <test name="slant"><const>roman</const></test>
    <test target="pattern" name="slant" compare="not_eq"><const>roman</const></test>
    <edit name="matrix" mode="assign">
      <times>
        <name>matrix</name>
        <matrix><double>1</double><double>0.2</double><double>0</double><double>1</double></matrix>
      </times>
    </edit>
    <edit name="slant" mode="assign"><const>oblique</const></edit>
    <edit name="embeddedbitmap" mode="assign"><bool>false</bool></edit>
  </match>
  <match target="font">
    <test name="weight" compare="less_eq"><const>medium</const></test>
    <test target="pattern" name="weight" compare="more_eq"><const>bold</const></test>
    <edit name="embolden" mode="assign"><bool>true</bool></edit>
    <edit name="weight" mode="assign"><const>bold</const></edit>
  </match>
EOF
    fi
    echo "</fontconfig>"
  } > "$tmp"
  "${SUDO[@]}" install -m 644 "$tmp" "$CONF_DIR/$CONF_NAME"
  rm -f "$tmp"
}

refresh_cache() {
  if command -v fc-cache >/dev/null 2>&1; then
    "${SUDO[@]}" fc-cache -f >/dev/null
  else
    echo "错误: 未找到 fc-cache，请先安装 fontconfig 包。" >&2
    exit 1
  fi
}

synthetic_works() {
  local emb mat
  emb=$(fc-match -f '%{embolden}' 'SimSun:weight=bold' 2>/dev/null || true)
  mat=$(fc-match -f '%{matrix}' 'SimSun:italic' 2>/dev/null || true)
  case "$emb" in
    True|true|1) ;;
    *) return 1 ;;
  esac
  [ -n "$mat" ] && [ "$mat" != "1 0 0 1" ]
}

is_true() {
  case "$1" in True|true|1) return 0 ;; *) return 1 ;; esac
}

FAILURES=0
TOTAL=0

check_one() {
  local label="$1" query="$2" expected_file="$3" kind="$4" style="$5"
  TOTAL=$((TOTAL + 1))

  local raw file weight slant emb matrix
  if ! raw=$(fc-match -f '%{file}\n%{weight}\n%{slant}\n%{embolden}\n%{matrix}\n' "$query" 2>/dev/null); then
    echo "[FAIL] $label ($query): fc-match 执行失败" >&2
    FAILURES=$((FAILURES + 1))
    return
  fi
  {
    IFS= read -r file || true
    IFS= read -r weight || true
    IFS= read -r slant || true
    IFS= read -r emb || true
    IFS= read -r matrix || true
  } <<< "$raw"

  local expected_path="$DEST_DIR/$expected_file"
  local ok=1 reason=""

  if [ "$file" != "$expected_path" ]; then
    ok=0
    reason="命中文件为 $file，期望 $expected_path"
  else
    case "$kind" in
      synth_cjk)
        case "$style" in
          reg)
            if is_true "$emb" || [ "${slant:-0}" != "0" ]; then ok=0; reason="正常体不应加粗/倾斜 (w=$weight s=$slant emb=$emb)"; fi
            ;;
          bold)
            if ! is_true "$emb" && { [[ ! "${weight:-0}" =~ ^[0-9]+$ ]] || [ "${weight:-0}" -lt 200 ]; }; then
              ok=0; reason="粗体未生效 (w=$weight emb=$emb)"
            fi
            ;;
          italic)
            if [ -z "$matrix" ] || [ "$matrix" = "1 0 0 1" ] || [ "${slant:-0}" = "0" ]; then
              ok=0; reason="斜体倾斜矩阵未生效 (s=$slant m=$matrix)"
            fi
            ;;
          bolditalic)
            if { ! is_true "$emb" && { [[ ! "${weight:-0}" =~ ^[0-9]+$ ]] || [ "${weight:-0}" -lt 200 ]; }; } || [ -z "$matrix" ] || [ "$matrix" = "1 0 0 1" ]; then
              ok=0; reason="粗斜体未同时生效 (w=$weight emb=$emb m=$matrix)"
            fi
            ;;
        esac
        ;;
      yahei)
        case "$style" in
          reg) if [ "${slant:-0}" != "0" ]; then ok=0; reason="正常体倾斜 (s=$slant)"; fi ;;
          bold) if [[ ! "${weight:-0}" =~ ^[0-9]+$ ]] || [ "$weight" -lt 200 ]; then ok=0; reason="粗体字重不符 (w=$weight)"; fi ;;
          italic) if [ -z "$matrix" ] || [ "$matrix" = "1 0 0 1" ]; then ok=0; reason="斜体倾斜矩阵未生效 (m=$matrix)"; fi ;;
          bolditalic)
            if { [[ ! "${weight:-0}" =~ ^[0-9]+$ ]] || [ "$weight" -lt 200 ]; } || [ -z "$matrix" ] || [ "$matrix" = "1 0 0 1" ]; then
              ok=0; reason="粗斜体未同时生效 (w=$weight m=$matrix)"
            fi
            ;;
        esac
        ;;
      latin)
        case "$style" in
          reg) if [[ ! "${weight:-0}" =~ ^[0-9]+$ ]] || [ "$weight" -ge 200 ] || [ "${slant:-0}" != "0" ]; then ok=0; reason="正常体属性不符 (w=$weight s=$slant)"; fi ;;
          bold) if [[ ! "${weight:-0}" =~ ^[0-9]+$ ]] || [ "$weight" -lt 200 ] || [ "${slant:-0}" != "0" ]; then ok=0; reason="粗体属性不符 (w=$weight s=$slant)"; fi ;;
          italic) if [[ ! "${slant:-0}" =~ ^[0-9]+$ ]] || [ "$slant" -lt 100 ]; then ok=0; reason="斜体属性不符 (s=$slant)"; fi ;;
          bolditalic) if [[ ! "${weight:-0}" =~ ^[0-9]+$ ]] || [ "$weight" -lt 200 ] || [[ ! "${slant:-0}" =~ ^[0-9]+$ ]] || [ "$slant" -lt 100 ]; then ok=0; reason="粗斜体属性不符 (w=$weight s=$slant)"; fi ;;
        esac
        ;;
    esac
  fi

  if [ "$ok" -eq 1 ]; then
    printf '  [OK] %-24s %-11s -> %-14s\n' "$label" "$style" "$expected_file"
  else
    printf '  [FAIL] %-22s %-11s %s (w=%s s=%s emb=%s m=%s)\n' "$label" "$style" "$reason" "${weight:-}" "${slant:-}" "${emb:-}" "${matrix:-}" >&2
    FAILURES=$((FAILURES + 1))
  fi
}

run_checks() {
  if ! command -v fc-match >/dev/null 2>&1; then
    echo "错误: 未找到 fc-match，请先安装 fontconfig 包。" >&2
    exit 1
  fi
  if [ -d "$DEST_DIR" ]; then
    DEST_DIR=$(cd "$DEST_DIR" && pwd -P)
  fi

  echo "== 字体命中与粗斜体自检（目录: $DEST_DIR）=="
  FAILURES=0
  TOTAL=0

  check_one "SimSun/宋体" "SimSun" simsun.ttc synth_cjk reg
  check_one "SimSun/宋体" "SimSun:bold" simsun.ttc synth_cjk bold
  check_one "SimSun/宋体" "SimSun:italic" simsun.ttc synth_cjk italic
  check_one "SimSun/宋体" "SimSun:bold:italic" simsun.ttc synth_cjk bolditalic
  check_one "宋体(中文名)" "宋体" simsun.ttc synth_cjk reg
  check_one "宋体(中文名)" "宋体:bold" simsun.ttc synth_cjk bold
  check_one "宋体(中文名)" "宋体:italic" simsun.ttc synth_cjk italic
  check_one "宋体(中文名)" "宋体:bold:italic" simsun.ttc synth_cjk bolditalic

  check_one "KaiTi/楷体" "KaiTi" simkai.ttf synth_cjk reg
  check_one "KaiTi/楷体" "KaiTi:bold" simkai.ttf synth_cjk bold
  check_one "KaiTi/楷体" "KaiTi:italic" simkai.ttf synth_cjk italic
  check_one "KaiTi/楷体" "KaiTi:bold:italic" simkai.ttf synth_cjk bolditalic
  check_one "楷体(中文名)" "楷体" simkai.ttf synth_cjk reg
  check_one "楷体(中文名)" "楷体:bold" simkai.ttf synth_cjk bold
  check_one "楷体(中文名)" "楷体:italic" simkai.ttf synth_cjk italic
  check_one "楷体(中文名)" "楷体:bold:italic" simkai.ttf synth_cjk bolditalic

  check_one "FangSong/仿宋" "FangSong" simfang.ttf synth_cjk reg
  check_one "FangSong/仿宋" "FangSong:bold" simfang.ttf synth_cjk bold
  check_one "FangSong/仿宋" "FangSong:italic" simfang.ttf synth_cjk italic
  check_one "FangSong/仿宋" "FangSong:bold:italic" simfang.ttf synth_cjk bolditalic
  check_one "仿宋(中文名)" "仿宋" simfang.ttf synth_cjk reg
  check_one "仿宋(中文名)" "仿宋:bold" simfang.ttf synth_cjk bold
  check_one "仿宋(中文名)" "仿宋:italic" simfang.ttf synth_cjk italic
  check_one "仿宋(中文名)" "仿宋:bold:italic" simfang.ttf synth_cjk bolditalic

  check_one "YaHei/微软雅黑" "Microsoft YaHei" msyh.ttc yahei reg
  check_one "YaHei/微软雅黑" "Microsoft YaHei:bold" msyhbd.ttc yahei bold
  check_one "YaHei/微软雅黑" "Microsoft YaHei:italic" msyh.ttc yahei italic
  check_one "YaHei/微软雅黑" "Microsoft YaHei:bold:italic" msyhbd.ttc yahei bolditalic
  check_one "微软雅黑(中文名)" "微软雅黑" msyh.ttc yahei reg
  check_one "微软雅黑(中文名)" "微软雅黑:bold" msyhbd.ttc yahei bold
  check_one "微软雅黑(中文名)" "微软雅黑:italic" msyh.ttc yahei italic
  check_one "微软雅黑(中文名)" "微软雅黑:bold:italic" msyhbd.ttc yahei bolditalic

  check_one "Times New Roman" "Times New Roman" times.ttf latin reg
  check_one "Times New Roman" "Times New Roman:bold" timesbd.ttf latin bold
  check_one "Times New Roman" "Times New Roman:italic" timesi.ttf latin italic
  check_one "Times New Roman" "Times New Roman:bold:italic" timesbi.ttf latin bolditalic

  check_one "Arial" "Arial" arial.ttf latin reg
  check_one "Arial" "Arial:bold" arialbd.ttf latin bold
  check_one "Arial" "Arial:italic" ariali.ttf latin italic
  check_one "Arial" "Arial:bold:italic" arialbi.ttf latin bolditalic

  check_one "Calibri" "Calibri" calibri.ttf latin reg
  check_one "Calibri" "Calibri:bold" calibrib.ttf latin bold
  check_one "Calibri" "Calibri:italic" calibrii.ttf latin italic
  check_one "Calibri" "Calibri:bold:italic" calibriz.ttf latin bolditalic

  local wq expected
  for pair in "SimSun:simsun.ttc" "宋体:simsun.ttc" "Microsoft YaHei:msyh.ttc" "微软雅黑:msyh.ttc"; do
    wq="${pair%%:*}"
    expected="${pair#*:}"
    TOTAL=$((TOTAL + 1))
    local got
    got=$(fc-match -f '%{file}' "$wq:prgname=wps" 2>/dev/null || true)
    if [ "$got" = "$DEST_DIR/$expected" ]; then
      printf '  [OK] %-24s %-11s -> %-14s\n' "$wq" "prgname=wps" "$expected"
    else
      printf '  [FAIL] WPS prgname=wps 下 %s 命中 %s，期望 %s\n' "$wq" "$got" "$DEST_DIR/$expected" >&2
      FAILURES=$((FAILURES + 1))
    fi
  done

  echo "== 自检结果: $((TOTAL - FAILURES))/$TOTAL 项通过 =="
  if [ "$FAILURES" -ne 0 ]; then
    echo "存在未通过项，请勿直接使用当前环境复核页码。" >&2
    return 1
  fi
}

uninstall_fonts() {
  echo "== 卸载字体（目录: $DEST_DIR，配置: $CONF_DIR/$CONF_NAME）=="
  local f removed=0
  for f in "${FONT_FILES[@]}"; do
    if [ -e "$DEST_DIR/$f" ] || "${SUDO[@]}" test -e "$DEST_DIR/$f"; then
      "${SUDO[@]}" rm -f "$DEST_DIR/$f"
      removed=$((removed + 1))
    fi
  done
  if [ -e "$CONF_DIR/$CONF_NAME" ] || "${SUDO[@]}" test -e "$CONF_DIR/$CONF_NAME"; then
    "${SUDO[@]}" rm -f "$CONF_DIR/$CONF_NAME"
    echo "已删除配置: $CONF_DIR/$CONF_NAME"
  fi
  if [ -d "$DEST_DIR" ] || "${SUDO[@]}" test -d "$DEST_DIR"; then
    if "${SUDO[@]}" rmdir "$DEST_DIR" 2>/dev/null; then
      echo "已删除空目录: $DEST_DIR"
    else
      echo "提示: $DEST_DIR 内还有其他文件，目录保留未删（仅删除本脚本管理的 ${#FONT_FILES[@]} 个字体文件）。"
    fi
  fi
  if command -v fc-cache >/dev/null 2>&1; then
    refresh_cache
  fi
  echo "卸载完成（删除 $removed 个托管字体文件）。"
  echo "提示：卸载后字体命中会回落到系统其他字体，分页基线随之变化；须重启自动化 WPS 实例并重新核对基线。"
}

if [ "$MODE" = "check" ]; then
  run_checks
  exit 0
fi

if [ "$DRY_RUN" -eq 1 ]; then
  echo "[dry-run] 动作: $([ "$MODE" = "uninstall" ] && echo 卸载 || echo 安装) | 范围: $([ "$USER_MODE" -eq 1 ] && echo user || echo system)（仅预览，不修改任何文件）"
  if [ "$MODE" = "uninstall" ]; then
    echo "[dry-run] 仅删除字体目录内 ${#FONT_FILES[@]} 个托管文件: $DEST_DIR"
    echo "[dry-run] 删除 fontconfig 配置: $CONF_DIR/$CONF_NAME"
    echo "[dry-run] 字体目录为空则 rmdir 移除，非空则保留: $DEST_DIR"
  else
    echo "[dry-run] 源压缩包: $ARCHIVE（含 ${#FONT_FILES[@]} 个字体文件）"
    echo "[dry-run] 字体目标目录: $DEST_DIR"
    echo "[dry-run] fontconfig 配置目录: $CONF_DIR ($CONF_NAME)"
  fi
  echo "[dry-run] 权限提升前缀: ${SUDO[*]:-(无)}"
  if [ "$MODE" = "uninstall" ]; then
    echo "[dry-run] 将执行: 删除托管字体文件与 $CONF_NAME -> rmdir 空目录 -> fc-cache -f"
  else
    echo "[dry-run] 将执行: 解压压缩包到临时目录 -> 17 文件存在性与 SHA256 校验 -> 安装字体(0644) -> 清理临时目录 -> 写入 $CONF_NAME -> fc-cache -f -> 检测并必要时补合成粗斜体规则 -> 全量 fc-match 自检"
  fi
  exit 0
fi

if [ "$MODE" = "uninstall" ]; then
  uninstall_fonts
  exit 0
fi

prepare_src_from_archive

for f in "${FONT_FILES[@]}"; do
  if [ ! -f "$SRC_DIR/$f" ]; then
    echo "错误: 压缩包内缺少字体文件 $f，归档内容不完整。请重新获取压缩包或用 scripts/pack_fonts.sh 重新打包。" >&2
    exit 1
  fi
done

if command -v sha256sum >/dev/null 2>&1 && [ -f "$SRC_DIR/SHA256SUMS" ]; then
  echo "== 校验解压后字体完整性 (sha256sum) =="
  (cd "$SRC_DIR" && sha256sum -c --quiet SHA256SUMS)
fi

echo "== 安装字体到 $DEST_DIR =="
"${SUDO[@]}" install -d -m 755 "$DEST_DIR" "$CONF_DIR"
for f in "${FONT_FILES[@]}"; do
  "${SUDO[@]}" install -m 644 "$SRC_DIR/$f" "$DEST_DIR/$f"
done
cleanup_stage
STAGE_DIR=""

echo "== 写入 fontconfig 配置 $CONF_DIR/$CONF_NAME =="
write_fontconfig_conf 0
refresh_cache

if synthetic_works; then
  echo "系统 fontconfig 合成粗斜体规则已生效，无需额外合成配置。"
else
  echo "未检测到可用的合成粗斜体规则（如 90-synthetic.conf 未启用），补充内置合成规则..."
  write_fontconfig_conf 1
  refresh_cache
fi

run_checks

echo
echo "完成。提示："
echo "- 安装/更新字体后，请重启本次自动化 WPS 实例再复核页码（运行中的 WPS 不会重扫字体）。"
if [ "$USER_MODE" -eq 1 ]; then
  echo "- 本次为 --user 用户级安装，仅对当前 HOME（$HOME）可见；隔离 HOME（如 /tmp/zj-wps-rpc-home）需使用默认系统级安装。"
fi
