# WSL 临时 Python/Qt 环境重建

优先直接运行 [../scripts/setup_wps_rpc_env.sh](../scripts/setup_wps_rpc_env.sh)（幂等一键重建）。本页手工清单用于理解原理和排障。

本流程已在 Ubuntu 26.04、WPS 12.1.2.29183、pywpsrpc 2.4.0 验证。只下载并解压到 `/tmp`，不使用 sudo，不写入系统目录。其他发行版先用包管理器核对等价包名，不盲目沿用 `t64` 名称。

## 一次性重建

```bash
uv venv --python 3.13 /tmp/zj-docx-qa-venv
uv pip install --python /tmp/zj-docx-qa-venv/bin/python \
  pypdf pillow pywpsrpc

mkdir -p /tmp/zj-docx-qa-packages /tmp/zj-docx-qa-libs
cd /tmp/zj-docx-qa-packages
apt-get download \
  libqt5core5t64 libqt5gui5t64 libqt5widgets5t64 \
  libqt5printsupport5t64 libqt5network5t64 libqt5dbus5t64 \
  libdouble-conversion3 libpcre2-16-0
for package in ./*.deb; do
  dpkg-deb -x "$package" /tmp/zj-docx-qa-libs
done
```

运行时将下面路径显式传给自动化进程：

```bash
LD_LIBRARY_PATH=/tmp/zj-docx-qa-libs/usr/lib/x86_64-linux-gnu
```

## 校验边界

- `pywpsrpc` 导入失败时先看实际缺失库，再补齐对应包。
- 仅设置 `LD_LIBRARY_PATH=/opt/kingsoft/wps-office/office6` 不能提供 Python 扩展需要的 `libQt5Core.so.5`。
- 不要把 WPS 的 `libQt5CoreKso.so.5.12.12` 链接成 `libQt5Core.so.5`：已实测会报 `version Qt_5.15 not found`。
- 不把 Python 环境变量或动态库路径全局 export 到用户的长期 shell；只给当前自动化命令传值。
- `/tmp` 清空后，本页的 venv、动态库和主技能中的完整 Office.conf 必须一起恢复。

## 显示与远程场景

- `DISPLAY` 必须指向可用的图形会话；当前项目常用 `:0`，但应先读取环境而不是硬编码猜测。
- SSH、远程终端或无交互任务仍需同一桌面用户、可用显示服务、完整独立组件配置和协议状态。
- 不使用 sudo 跨越用户/HOME 边界，不复制账号令牌或云配置到新 HOME。
- `createWpsRpcInstance()` 成功后仍须检查 `getWpsApplication()`；这是两个不同证据。

## pywpsrpc API 实测差异（WPS 12.1.2 + pywpsrpc 2.4.0）

- `doc.Fields.Count`、`field.Type` 直接返回 `int`，不是 `(hr, value)`；`doc.Content`、`field.Code`、`field.Result` 直接返回 Range 对象。
- `Selection.get_Information(...)` 返回 `(hr, value)`；Range 没有 `Information` 方法，取页码用 `range.Select()` 后读 `app.Selection.get_Information(wdActiveEndAdjustedPageNumber)`。
- `doc.Bookmarks.Exists(name)` 返回 `(hr, bool)`；officecli 生成的文档可能 `Bookmarks.Count=0`，目录只有 TOC 域和 PAGEREF 缓存，没有 `_Toc` 书签。
- 更新目录必须整体 `field.Update()` TOC 域；在无书签文档上逐条更新 PAGEREF 会得到"错误!未定义书签"。
- 探针脚本若 `os._exit()` 前不 flush，stdout 缓冲会丢失；一律 `python -u` 或 `flush=True`。
