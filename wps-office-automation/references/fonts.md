# WSL 下使用 Windows 字体

WPS 排版通过 fontconfig 找字。文档指定的字体（仿宋、宋体、黑体等）缺失时会被静默替换成其他字体，字形宽度不同直接导致分页漂移——这是"同一文档不同环境页数不一致"的常见根因。处理顺序：先诊断命中情况，缺失再安装，最后回到分页契约验收。

## 诊断

```bash
fc-list :lang=zh family | sort -u   # 当前可见的中文字体
fc-match 仿宋                        # 应命中 simfang.ttf: "FangSong"
fc-match SimSun                      # 应命中 simsun.ttc: "SimSun"
fc-match 黑体                        # 应命中 simhei.ttf: "SimHei"
fc-match "Times New Roman"
```

本类公文/方案文档常用字体：仿宋、宋体、黑体、楷体、Times New Roman、Calibri。逐个 `fc-match`，若返回的是别的字体名（如 Droid Sans Fallback、Fandol*），说明被替换，排版结果不可信。

## 无 sudo 安装（用户级）

Windows 字体在 WSL 里直接从 `/mnt/c/Windows/Fonts` 取：

```bash
mkdir -p ~/.local/share/fonts/win
cd ~/.local/share/fonts/win
for f in simsun.ttc simfang.ttf simhei.ttf simkai.ttf msyh.ttc times.ttf arial.ttf calibri.ttf; do
  [ -f "/mnt/c/Windows/Fonts/$f" ] && cp -n "/mnt/c/Windows/Fonts/$f" .
done
fc-cache -f
```

- `.ttc`（字体合集）fontconfig 可直接使用，无需拆分。
- 也可用软链代替复制，但 `/mnt/c` 未挂载时字体会失效，自动化场景建议复制。
- 系统级安装（`/usr/local/share/fonts/`，需 sudo）对多用户/多 HOME 更省事，但只在有授权且确有需要时用，不作为默认动作。
- 许可：Windows 字体随 Windows 授权，仅限本机使用，不要随项目仓库或交付物分发。

## 隔离 HOME 的可见性

自动化进程用 `HOME=/tmp/zj-wps-rpc-home` 启动时，fontconfig 的**用户级**字体目录（`~/.local/share/fonts`）随之切换：装在真 HOME 下的用户级字体对自动化实例不可见，必须在隔离 HOME 里补一份（复制或软链后 `fc-cache -f`）。

**系统级**字体目录（`/usr/share/fonts`、`/usr/local/share/fonts`）不随 HOME 变化，两个 HOME 都能命中。已实测：本机字体装在 `/usr/local/share/fonts/win-bid-v1130/`，日常 HOME 与隔离 HOME 的 `fc-match 仿宋/SimSun/黑体` 结果完全一致。

安装或补齐字体后，必须重启本次自动化 WPS 实例再验收，运行中的实例不会重新扫描字体。

## 验收

1. 在自动化实际使用的 HOME 下重跑 `fc-match`，确认每个文档字体都命中目标字体而非替代品。
2. 重跑只读冒烟脚本确认打开与页数。
3. 若分页仍与基线不同，回到主技能"页数不一致是停止信号"：核对 WPS 构建、DPI、组件模式等其他因素，不得用新页数覆盖按基线环境生成的目录缓存。
