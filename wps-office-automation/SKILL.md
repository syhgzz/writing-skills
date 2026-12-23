---
name: wps-office-automation
description: "Use when 在 WSL/Linux 用 WPS、pywpsrpc 或 officecli 打开、更新、保存、导出 DOCX，或遇到 getWpsApplication 超时、-2147483640、用户协议弹窗、DISPLAY/X11 焦点失败、重启后 /tmp 被清空、libQt5Core.so.5 缺失、中文方框或字体缺失被替换、同一文档页数不一致、目录页码与实际页不符、页脚跳号、需要导出 PDF 复核页码时。"
---

# WPS Office 自动化与页码校验

## 核心原则

把 **RPC 可用、文档能打开、分页可信、目录内容保持、正式文件写回** 分开验收。任何一层失败都只保留工作副本，不把中间成功包装成整体完成。

## 强制边界

- 不修改日常 `~/.config/Kingsoft/Office.conf`，优先使用隔离的临时 HOME。不得用 sudo/root 启动用户桌面上的 WPS。
- 使用 `/tmp` 时，重启或清理后必须同时恢复配置、Python 环境和动态库；少一项都不能假设仍然可用。
- `AcceptedEULA=true` 只能恢复已经由用户接受过的历史状态。用户未接受时，让其在可见 WPS 中自行阅读并确认，不代为接受。
- 不批量杀 WPS 进程。存在用户文档窗口时不发送键盘事件、不退出 Application、不清理其后台进程。

## 快速恢复

优先运行 [scripts/setup_wps_rpc_env.sh](scripts/setup_wps_rpc_env.sh)：幂等重建隔离 HOME（含完整四项 Office.conf）、`/tmp/zj-docx-qa-venv` 和 Qt 动态库，不 sudo、不碰日常配置。手工逐步骤的做法见 [references/environment.md](references/environment.md)。

随后运行真实只读冒烟测试（命令中的 `scripts/` 相对于本 skill 目录）：

```bash
DISPLAY=:0 HOME=/tmp/zj-wps-rpc-home \
LD_LIBRARY_PATH=/tmp/zj-docx-qa-libs/usr/lib/x86_64-linux-gnu \
/tmp/zj-docx-qa-venv/bin/python \
scripts/wps_rpc_smoke.py \
  --doc /absolute/path/to/对照文件.docx
```

必须同时满足：`createHr=0`、`getApplicationHr=0`、`openHr=0`、`readOnly=true`、`unchanged=true`。只有 `createHr=0` 不代表已经连接 WPS。

## 更新页码的交付契约

用 [scripts/wps_rpc_toc_pages.py](scripts/wps_rpc_toc_pages.py) 承载第 2-4 条：默认只读核查（输出 `mismatches` 列表）；`--save-copy <path>` 在脚本自建的工作副本上更新后另存，绝不直接改原文件。

1. 备份正式文件并记录 SHA-256，只处理工作副本。
2. 整体更新 TOC 域（不能逐条改 PAGEREF 缓存：officecli 等工具生成的文档可能 `Bookmarks.Count=0`，没有 `_Toc` 书签，逐条更新会得到"错误!未定义书签"），同步 PAGE 域，执行 `Repaginate()`，再读取实际页数。
3. 对每个目录条目，选中正文同名标题段落后用 `Selection.get_Information(wdActiveEndAdjustedPageNumber)` 读取显示页码，与目录缓存逐项比较。物理页号使用另一属性，不得混用；没有书签时用"目录条目 ↔ 正文同名标题"比对，不要假设书签存在。
4. 连续两轮总页数稳定、所有引用无失配后才保存；保存后重新打开并在同一环境导出 PDF 复核。
5. 最终写回前重新校验正式文件与工作副本哈希。任何异常都保留正式文件原状。

### 页数不一致是停止信号

同一哈希文档出现不同页数时，不得直接采用新页数或静态替换页码。先只读比较可信环境的基线，核对 WPS 构建、字体、组件模式、DPI、打印和兼容性设置。其中"字体"指按 [references/fonts.md](references/fonts.md) 用 `fc-match` 逐字体验证命中与替换情况，并在自动化实际使用的 HOME 下核对。未解释清楚前，不更新正式文件。

### 目录更新也是内容变更

如果更新目录导致条目数变化、白皮书子目录混入、层级或格式改变、书签被重命名或删除，这不是单纯格式问题。恢复原策展目录和有效书签，再同步页码；不能接受"页码更新了，所以结果可用"。

## 无 WPS RPC 时的替代验证

RPC 不可用但要核对目录页码、页脚连续性时，用 [references/docx-verification.md](references/docx-verification.md) 的 officecli + 无头 Chrome 路径：`officecli view ... outline/stats/validate` 看结构，HTML 导出后用无头 Chrome 分页解析最终 DOM，与实际标题页逐项比对。这是本项目已验证的第二条可信路径。

## 故障速查

| 现象 | 处理 |
|---|---|
| `getWpsApplication` 超时、`-2147483640` | 检查完整四项配置、协议/恢复弹窗和可见窗口；有界等待后停止，不无限重启 |
| 重启后突然失效 | 检查 `/tmp` 下的 venv、Qt 库和完整配置是否同时被清空；重跑 setup 脚本 |
| `libQt5Core.so.5` 缺失 | 按环境参考补齐系统 Qt；仅加入 WPS `office6` 不够 |
| 把 `libQt5CoreKso` 冒充 `libQt5Core` | 不要这样做；已验证会报 `version Qt_5.15 not found` |
| 手动 GUI 正常但 RPC 失败 | 这是自动化环境问题，不是 DOCX 损坏证据 |
| `xdotool` 焦点失败或黑屏 | 不盲发快捷键；优先修复 RPC 或请用户在可信 GUI 中操作 |
| officecli 校验显示旧内容 | 先关闭其驻留文件会话并重新读取；不得把驻留缓存覆盖回新文件 |
| 保存后目录项或书签异常 | 停止写回，按原结构、书签、字段和实际页码分别验收 |
| 同一文档 officecli 与 WPS 页数不同 | 渲染器分页差异，按"页数不一致是停止信号"处理；不得用 WPS 页数覆盖按另一环境生成的目录缓存，先统一定稿环境 |
| 中文方框/乱码、字体被替换、跨环境分页漂移 | 按 `references/fonts.md` 用 `fc-match` 逐字体核对；注意隔离 HOME 下用户级字体不可见，系统级字体不受影响 |
| `Quit` 后仍有自动化进程 | `Quit` 返回不等于启动脚本和组件进程完全退出；用 `processId` 核对父子关系，只清理本次测试的精确 PID，不影响用户窗口 |

## 证据表述

- `openHr=0` 只证明该次打开成功，不证明页码正确。
- "能手动打开"不等于"当前 RPC 环境可打开"。
- "页数已更新"不等于"目录结构、格式和书签保持不变"。
- 未取得可信渲染时写"分页未验证"，不得写"全部页码正确"。

## 工具

- [环境重建脚本](scripts/setup_wps_rpc_env.sh)：幂等一键恢复隔离 HOME、venv、Qt 库。
- [环境重建与依赖说明](references/environment.md)：手工步骤与排障细节。
- [只读 RPC 冒烟脚本](scripts/wps_rpc_smoke.py)：验证连接、打开、页数和文件哈希；默认不更新、不保存，也不退出并非由脚本启动的 WPS。
- [目录页码核查/更新脚本](scripts/wps_rpc_toc_pages.py)：目录条目与正文同名标题的显示页码逐项比对、整体更新 TOC 域、两轮稳定、另存副本并导出 PDF 复核。
- [无 RPC 验证参考](references/docx-verification.md)：officecli + 无头 Chrome 的页码核验与已知渲染坑。
- [字体安装脚本](scripts/install_fonts.sh)：安装/卸载 `fonts/win_fonts.tar.xz` 压缩包内置的 7 种 Windows 字体（宋体、楷体、微软雅黑、仿宋、Times New Roman、Arial、Calibri），安装时自动解压到临时目录并校验，默认系统级安装并自检粗/斜/正常命中，支持 `--user`/`--check`/`--uninstall`/`--dry-run`。
- [WSL / Linux 使用 Windows 字体](references/fonts.md)：内置字体说明、系统级/用户级安装、粗斜体合成机制、隔离 HOME 可见性与验收。
