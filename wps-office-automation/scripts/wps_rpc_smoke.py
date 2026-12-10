#!/usr/bin/env python3
import argparse
import hashlib
import json
import os
import sys
from pathlib import Path


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description="WPS RPC 只读打开与页数冒烟测试")
    parser.add_argument("--doc", type=Path, help="要只读打开的 DOCX；省略时新建不保存的空白文档")
    parser.add_argument("--expect-pages", type=int, help="可选的期望页数；不一致时返回失败且不保存")
    parser.add_argument("--visible", action="store_true", help="脚本启动的新实例保持可见，便于检查弹窗")
    args = parser.parse_args()
    report = {}
    app = None
    doc = None
    owns_process = False
    before_hash = None
    path = None
    try:
        from pywpsrpc.rpcwpsapi import createWpsRpcInstance, wpsapi
        from pywpsrpc.common import QtApp

        path = args.doc.resolve() if args.doc else None
        if path:
            assert path.is_file(), path
            before_hash = sha256(path)
        qapp = QtApp([])
        hr, rpc = createWpsRpcInstance()
        report["createHr"] = hr
        assert hr == 0 and rpc is not None
        rpc.setStartTimeout(60000000)
        hr, app = rpc.getWpsApplication()
        report["getApplicationHr"] = hr
        assert hr == 0 and app is not None
        _, process_id = rpc.getProcessPid()
        owns_process = process_id > 0
        report["processId"] = process_id
        report["name"] = app.Name
        report["version"] = app.Version
        report["build"] = app.Build
        if owns_process:
            app.Visible = args.visible
        if path:
            hr, doc = app.Documents.Open(str(path), ReadOnly=True, AddToRecentFiles=False)
        else:
            hr, doc = app.Documents.Add()
        report["openHr"] = hr
        assert hr == 0 and doc is not None
        report["title"] = doc.Name
        report["readOnly"] = doc.ReadOnly
        hr, pages = doc.ComputeStatistics(wpsapi.wdStatisticPages)
        report["computeHr"] = hr
        assert hr == 0
        report["pages"] = pages
        if args.expect_pages is not None:
            report["expectedPages"] = args.expect_pages
            report["expectedPagesMatch"] = pages == args.expect_pages
    except Exception as error:
        report["error"] = f"{type(error).__name__}: {error}"
    finally:
        if doc is not None:
            doc.Close(wpsapi.wdDoNotSaveChanges)
        if app is not None and owns_process:
            app.Quit(wpsapi.wdDoNotSaveChanges)
        report["closedWithoutSaving"] = True
        if path and before_hash is not None:
            report["unchanged"] = sha256(path) == before_hash
    report["success"] = (
        report.get("createHr") == 0
        and report.get("getApplicationHr") == 0
        and report.get("openHr") == 0
        and report.get("computeHr") == 0
        and report.get("expectedPagesMatch", True)
        and report.get("unchanged", True)
        and (not args.doc or report.get("readOnly") is True)
    )
    print(json.dumps(report, ensure_ascii=False, indent=2), flush=True)
    os._exit(0 if report["success"] else 1)


if __name__ == "__main__":
    main()
