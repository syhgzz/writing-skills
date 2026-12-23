# WSL / Linux 下使用 Windows 字体

WPS 排版通过 fontconfig 找字。文档指定的字体（仿宋、宋体、楷体等）缺失时会被静默替换成其他字体，字形宽度不同直接导致分页漂移——这是“同一文档不同环境页数不一致”的常见根因。处理顺序：先诊断命中情况，缺失再安装，最后回到分页契约验收。

## 内置 Windows 字体与一键安装（推荐）

本技能 `fonts/` 存放压缩包 `win_fonts.tar.xz`（约 38 MiB，已纳入 git 管理，`fonts/.gitattributes` 已标记为二进制文件）。压缩包内扁平打包了 7 种字体的 17 个文件及完整性清单 `SHA256SUMS`，字体全部取自 Windows `/mnt/c/Windows/Fonts/` 的最新版本。单文件约 38 MiB，低于 GitHub 50 MiB 警告线与 100 MiB 硬限制，**普通 git 直接跟踪即可，不需要 Git LFS**。

| 字体 | 族名（英文 / 中文） | 内置文件 | 正常 / 粗体 / 斜体实现方式 |
|---|---|---|---|
| 宋体 | SimSun / 宋体（附 NSimSun） | `simsun.ttc` | 原生 Regular；粗体、斜体由 fontconfig 合成 |
| 楷体 | KaiTi / 楷体 | `simkai.ttf` | 原生 Regular；粗体、斜体由 fontconfig 合成 |
| 仿宋 | FangSong / 仿宋 | `simfang.ttf` | 原生 Regular；粗体、斜体由 fontconfig 合成 |
| 微软雅黑 | Microsoft YaHei / 微软雅黑 | `msyh.ttc`、`msyhbd.ttc` | 原生 Regular、原生 Bold；斜体合成（Windows 也无独立 Italic 文件） |
| Times New Roman | Times New Roman | `times.ttf`、`timesbd.ttf`、`timesi.ttf`、`timesbi.ttf` | 原生四件套（Regular / Bold / Italic / Bold Italic） |
| Arial | Arial | `arial.ttf`、`arialbd.ttf`、`ariali.ttf`、`arialbi.ttf` | 原生四件套 |
| Calibri | Calibri | `calibri.ttf`、`calibrib.ttf`、`calibrii.ttf`、`calibriz.ttf` | 原生四件套 |

### 默认系统级安装

把完整技能目录（含 `fonts/win_fonts.tar.xz`）拷到目标 Linux 服务器，或直接 `git clone` 仓库后进入技能目录执行：

```bash
bash scripts/install_fonts.sh
```

默认行为：

- 字体装到 `/usr/local/share/fonts/win_fonts/`，fontconfig 配置写到 `/etc/fonts/conf.d/62-wps-office-fonts.conf`；非 root 且目标目录不可写时自动使用 `sudo`。
- 安装过程需 `tar` 和 `xz`：自动把压缩包解压到临时目录（`${TMPDIR:-/tmp}/wps-fonts.XXXXXX`）；精简系统若缺 `xz`，脚本会在解压前明确报错并提示安装 `xz-utils`。临时目录在字体复制完成后或任何报错退出时都会自动清理。
- 写入目标目录之前，先检查 17 个字体齐全并执行 `sha256sum -c` 校验（损坏直接中止、不往目标目录写入任何字体）；装完执行 `fc-cache -f` 并自动运行 48 项 `fc-match` 自检（7 种字体的中文/英文族名 × 正常/粗体/斜体/粗斜体，外加 WPS `prgname=wps` 匹配检查），任一未命中立即返回非零退出码。
- 系统级字体目录与 `/etc/fonts/conf.d` 不随 `HOME` 切换失效：自动化用 `HOME=/tmp/zj-wps-rpc-home` 启动时同样命中，无需给隔离 HOME 单独复制字体。
- 若目标精简系统未启用 `90-synthetic.conf`，脚本会自动检测并在 `62-wps-office-fonts.conf` 中写入与上游等价的合成粗斜体规则，保证合成粗斜体在 fontconfig 层生效。
- 脚本幂等，可重复执行；也可用 `--dest <dir>`、`--conf-dir <dir>` 指定自定义路径（见 `--help`）。

常用辅助命令：

```bash
bash scripts/install_fonts.sh --dry-run   # 预览默认路径与是否使用 sudo，不修改系统
bash scripts/install_fonts.sh --check     # 只读自检当前环境命中与粗斜体属性，不写文件
bash scripts/install_fonts.sh --user      # 无 sudo 装到当前 HOME（用户级），隔离 HOME 不可见
bash scripts/install_fonts.sh --uninstall # 卸载本脚本安装的字体与配置（默认系统级，自动 sudo）
bash scripts/install_fonts.sh --help      # 查看全部参数
```

`--uninstall` 与安装路径规则完全对称：

- 默认卸载系统级安装（`/usr/local/share/fonts/win_fonts/` 与 `/etc/fonts/conf.d/62-wps-office-fonts.conf`，需要时自动 sudo）；卸载 `--user` 安装用 `bash scripts/install_fonts.sh --uninstall --user`（不加 sudo），自定义路径安装带上相同的 `--dest` / `--conf-dir`。
- 只删除 17 个托管字体文件和 `62-wps-office-fonts.conf`；目标目录**只有在为空时**才移除，目录里手放的其他字体文件不会被删。
- 卸载不解压也不读取压缩包、不需要 `xz`（即使 `win_fonts.tar.xz` 已被删除也能清理系统残留），卸载后自动 `fc-cache -f`。`--check` 同样只读自检，不碰压缩包和 `xz`。
- `--uninstall` 可配合 `--dry-run` 预览。卸载后字体命中会回落到系统其他字体，分页基线随之变化，须重启自动化 WPS 实例并重新核对基线。

### 更新字体版本（重新打包）

需要同步新版 Windows 字体时，在 WSL（或有源字体目录的环境）中执行：

```bash
bash scripts/pack_fonts.sh                    # 默认从 /mnt/c/Windows/Fonts 读取
bash scripts/pack_fonts.sh --src /path/to/src # 或指定其他源目录
```

- 脚本固定打包 17 个目标文件并重新生成包内 `SHA256SUMS`，统一 `0644` 权限、固定时间戳与属主、单线程 `xz -6` 压缩，**相同输入与工具版本下两次打包产物 sha256 完全一致**（适合纳入 git，避免无意义的二进制 diff）。
- 打包后先在临时目录解压自检 SHA-256，通过后才原子替换 `fonts/win_fonts.tar.xz`；缺任何一个源文件都会报错退出且不改动旧归档。
- 更新后提交到私有仓库：`git add wps-office-automation/fonts/win_fonts.tar.xz` 后 `git commit`。注意每次换版都会向 git 历史写入一个新的大 blob，字体无需频繁换版。

### 粗斜体与版本注意事项

- 宋体、仿宋、楷体在 Windows 官方就只发布 Regular，粗体/斜体本来就是合成效果；Linux 下由 fontconfig 的 `embolden` 与倾斜矩阵 `matrix` 实现，自检直接断言这些属性生效。
- `simsunb.ttf` **不是宋体粗体**，它是 `SimSun-ExtB`（扩展 B 生僻字库，独立族名），不要当粗体打包。Light 字重（`msyhl.ttc`、`calibril*.ttf`）未内置。
- 内置 Times New Roman（7.13）/ Arial（7.07）是 Windows 新版，会压过 apt `ttf-mscorefonts-installer` 安装的旧版（Times 2.82，位于 `/usr/share/fonts/truetype/msttcorefonts/`）被 `fc-match` 优先命中；内置楷体补齐后，`fc-match 楷体` 也会从 Noto Sans 等替代字体变为 `simkai.ttf`。
- **安装前后若 `fc-match` 命中发生变化，说明字体基线已变**：历史文档页码复核必须按主技能“页数不一致是停止信号”重新核对基线，不得用新字体环境的页码直接覆盖按旧基线生成的目录缓存。
- 许可：压缩包内的 Windows 字体（微软/中易授权字体）仅限在已获相应授权的内部机器/服务器间配合本技能部署使用。**本字体包已纳入本地 git 管理，只应存放在私有/已获授权的内部仓库，切勿 push 到公开仓库**（一旦推入公开历史，即使后续删除文件也会留在提交历史中，须重写历史才能清除），也不要对外公开分发。手工补装的其他 Windows 字体同样遵守此边界。

## 诊断

```bash
fc-list :lang=zh family | sort -u   # 当前可见的中文字体
fc-match 仿宋                        # 应命中 simfang.ttf: "FangSong"
fc-match SimSun                      # 应命中 simsun.ttc: "SimSun"
fc-match 楷体                        # 应命中 simkai.ttf: "KaiTi"
fc-match "Times New Roman"           # 内置包安装后应命中 .../win_fonts/times.ttf
```

内置包覆盖上述 7 种字体；若文档另外指定黑体（SimHei）等未内置字体，同样先 `fc-match` 逐个核对。若返回的是别的字体（如 Noto Sans、Droid Sans Fallback、Fandol*、Liberation*），说明被替换，排版结果不可信。

## 手工补装其他字体（备用，如黑体）

内置包未包含黑体 `simhei.ttf`。在 WSL 中需要补装它时，可从 `/mnt/c/Windows/Fonts` 复制（无 sudo 装到当前 HOME 的用户级目录）：

```bash
mkdir -p ~/.local/share/fonts/win
install -m 644 /mnt/c/Windows/Fonts/simhei.ttf ~/.local/share/fonts/win/
fc-cache -f
```

- `.ttc`（字体合集）fontconfig 可直接使用，无需拆分。
- 用 `install -m 644` 而不是裸 `cp`，可避免 `/mnt/c` 源文件自带的只读 `0555` 权限让后续覆盖失败；指向 `/mnt/c` 的软链在 Windows 盘未挂载时会失效，自动化场景用实体文件。
- 自动化使用隔离 HOME 时，补装黑体等额外字体应装到系统级目录（`sudo install -m 644 ... /usr/local/share/fonts/...` 后 `sudo fc-cache -f`），或对该 HOME 单独做用户级安装。

## 隔离 HOME 的可见性

自动化进程用 `HOME=/tmp/zj-wps-rpc-home` 启动时，fontconfig 的**用户级**字体目录（`~/.local/share/fonts`）和用户级配置目录（`~/.config/fontconfig/conf.d`）随之切换：装在真 HOME 下的用户级字体（`--user` 安装或手工装到 `~/.local/share/fonts`）对自动化实例不可见。须改用默认系统级安装，或在隔离 HOME 下补一份并自检：

```bash
HOME=/tmp/zj-wps-rpc-home bash scripts/install_fonts.sh --user
```

**系统级**安装（默认 `bash scripts/install_fonts.sh`）写到 `/usr/local/share/fonts` 与 `/etc/fonts/conf.d`，日常 HOME 与隔离 HOME 都能命中。本技能脚本在隔离 HOME 与日常 HOME 下已实测命中结果一致（含 `prgname=wps` 检查）。

安装或补齐字体后，必须重启本次自动化 WPS 实例再验收，运行中的实例不会重新扫描字体。

## 验收

1. 在自动化实际使用的 HOME 下运行 `bash scripts/install_fonts.sh --check`，并对文档额外用到的字体逐个 `fc-match`，确认都命中目标字体而非替代品。
2. 重跑只读冒烟脚本确认打开与页数。
3. 若分页仍与基线不同，回到主技能“页数不一致是停止信号”：核对 WPS 构建、DPI、组件模式等其他因素，不得用新页数覆盖按基线环境生成的目录缓存。
