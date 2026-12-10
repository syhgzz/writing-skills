#!/usr/bin/env python3
"""WPS 目录页码核查与更新（承载 SKILL.md 交付契约第 2-4 条）。

默认只读核查：以 ReadOnly 打开文档，把目录条目（标题+缓存页码）与正文同名
标题的实际显示页码逐项比对。实际页码通过选中标题段落后读
Selection.get_Information(wdActiveEndAdjustedPageNumber) 获得，不依赖书签。

--save-copy：在脚本自建的工作副本上整体更新 TOC 域（不能逐条改 PAGEREF
缓存，无书签时会变成"错误!未定义书签"），Repaginate 两轮总页数稳定且
所有条目无失配后另存；随后重新打开并导出 PDF 复核。不覆盖原文件。
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import tempfile
from pathlib import Path

FMT_DOCX = 12  # wdFormatXMLDocument
FMT_PDF = 17  # wdExportFormatPDF
TOC_LINE = re.compile(r"^(?P<title>.+?)\t(?P<page>\d+)$")


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def as_int(value):
    """pywpsrpc 的属性有时直接返回 int，有时返回 (hr, int)。"""
    if isinstance(value, tuple):
        hr, number = value
        assert hr == 0, number
        return number
    return int(value)


def norm(text):
    return "".join(text.split())


def iter_paragraphs(doc):
    count = as_int(doc.Paragraphs.Count)
    for i in range(1, count + 1):
        hr, p = doc.Paragraphs.Item(i)
        if hr == 0 and p is not None:
            yield i, p


def get_pages(doc, wpsapi):
    hr, pages = doc.ComputeStatistics(wpsapi.wdStatisticPages)
    assert hr == 0, pages
    return pages


def collect_toc(doc, app, wpsapi):
    """目录条目与正文标题页码比对。

    返回 (entries, skipped)。entries 中 actual 为正文同名标题的显示页码；
    找不到正文标题的条目放入 skipped 并计为失配。
    """
    toc_entries = []  # (title, cached)
    headings = {}  # norm(title) -> page
    in_toc = False
    for _, p in iter_paragraphs(doc):
        text = p.Range.Text.strip()
        if not text:
            continue
        m = TOC_LINE.match(text)
        if m and not in_toc and not toc_entries:
            in_toc = True  # 第一条 标题\t页码 即目录开始
        if in_toc and m:
            toc_entries.append((m.group("title").strip(), m.group("page")))
            continue
        if in_toc and not m:
            in_toc = False  # 目录结束，之后进入正文
        if not toc_entries:
            continue
        headings.setdefault(norm(text), p)
    entries = []
    skipped = []
    for title, cached in toc_entries:
        key = norm(title)
        p = headings.get(key)
        actual = None
        if p is not None:
            p.Range.Select()
            actual = as_int(app.Selection.get_Information(
                wpsapi.wdActiveEndAdjustedPageNumber))
        entry = {"title": title, "cached": cached, "actual": actual,
                 "match": actual is not None and cached.isdigit()
                 and int(cached) == actual}
        entries.append(entry)
        if actual is None:
            skipped.append(title)
    return entries, skipped


def update_mode(doc, app, out, source, before_hash, report, wpsapi):
    """整体更新 TOC 域 -> Repaginate 两轮稳定 -> 另存副本 -> 重开导出 PDF 复核。"""
    count = as_int(doc.Fields.Count)
    updated = 0
    for i in range(1, count + 1):
        hr, field = doc.Fields.Item(i)
        if hr != 0 or field is None:
            continue
        if as_int(field.Type) == wpsapi.wdFieldTOC:
            hr = field.Update()
            if hr == 0:
                updated += 1
    report["updatedTocFields"] = updated
    assert updated > 0, "未找到 TOC 域，停止"

    doc.Repaginate()
    report["pagesRound1"] = get_pages(doc, wpsapi)
    doc.Repaginate()
    report["pagesRound2"] = get_pages(doc, wpsapi)
    report["pagesStable"] = report["pagesRound1"] == report["pagesRound2"]
    assert report["pagesStable"], "两轮总页数不稳定，停止"
    entries, _ = collect_toc(doc, app, wpsapi)
    report["updatedEntries"] = len(entries)
    report["updatedMismatches"] = len([e for e in entries if not e["match"]])
    assert report["updatedMismatches"] == 0, "更新后仍有页码失配，停止"

    out = out.resolve()
    hr = doc.SaveAs2(str(out), FileFormat=FMT_DOCX)
    report["saveHr"] = hr
    assert hr == 0, hr
    doc.Close(wpsapi.wdDoNotSaveChanges)
    report["sourceUnchanged"] = sha256(source) == before_hash

    hr, doc2 = app.Documents.Open(str(out), ReadOnly=True, AddToRecentFiles=False)
    assert hr == 0 and doc2 is not None
    report["reopenHr"] = hr
    report["reopenPages"] = get_pages(doc2, wpsapi)
    report["reopenTocRefs"] = len(collect_toc(doc2, app, wpsapi)[0])
    pdf = out.with_suffix(".pdf")
    hr = doc2.ExportAsFixedFormat(OutputFileName=str(pdf), OutputFormat=FMT_PDF)
    report["exportHr"] = hr
    if hr == 0 and pdf.is_file():
        try:
            from pypdf import PdfReader
            report["pdfPages"] = len(PdfReader(str(pdf)).pages)
        except Exception as error:  # pypdf 仅用于复核，失败不阻断
            report["pdfError"] = str(error)
    doc2.Close(wpsapi.wdDoNotSaveChanges)

    report["success"] = (
        report.get("saveHr") == 0
        and report.get("reopenHr") == 0
        and report["reopenPages"] == report["pagesRound2"]
        and report["reopenTocRefs"] == report["tocRefs"]
        and report.get("pdfPages") in (None, report["pagesRound2"])
        and report["sourceUnchanged"]
    )


def main():
    parser = argparse.ArgumentParser(description="WPS 目录页码核查/更新")
    parser.add_argument("--doc", type=Path, required=True, help="要核查的 DOCX")
    parser.add_argument("--save-copy", type=Path,
                        help="更新模式：另存到该路径（原文件只读不动）")
    args = parser.parse_args()

    report = {"doc": str(args.doc)}
    app = doc = None
    owns_process = False
    tmpdir = None
    source = args.doc.resolve()
    assert source.is_file(), source
    before_hash = sha256(source)
    work = source
    if args.save_copy:
        tmpdir = Path(tempfile.mkdtemp(prefix="wps-toc-"))
        work = tmpdir / source.name
        shutil.copy2(source, work)
    try:
        from pywpsrpc.rpcwpsapi import createWpsRpcInstance, wpsapi
        from pywpsrpc.common import QtApp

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
        if owns_process:
            app.Visible = False
        hr, doc = app.Documents.Open(str(work), ReadOnly=not args.save_copy,
                                     AddToRecentFiles=False)
        report["openHr"] = hr
        assert hr == 0 and doc is not None
        report["readOnly"] = doc.ReadOnly
        report["pages"] = get_pages(doc, wpsapi)
        entries, skipped = collect_toc(doc, app, wpsapi)
        report["tocRefs"] = len(entries)
        report["mismatches"] = [e for e in entries if not e["match"]]
        report["unchanged"] = sha256(source) == before_hash

        if not args.save_copy:
            report["success"] = (
                report.get("openHr") == 0
                and report.get("readOnly") is True
                and report.get("unchanged", True)
                and report["tocRefs"] > 0
                and not report["mismatches"]
            )
        else:
            update_mode(doc, app, args.save_copy, source, before_hash,
                        report, wpsapi)
    except Exception as error:
        report["error"] = f"{type(error).__name__}: {error}"
        report["success"] = False
    finally:
        try:
            if doc is not None:
                doc.Close(0)
            if app is not None and owns_process:
                app.Quit(0)
        except Exception:
            pass
        if tmpdir is not None:
            shutil.rmtree(tmpdir, ignore_errors=True)
    print(json.dumps(report, ensure_ascii=False, indent=2), flush=True)
    os._exit(0 if report.get("success") else 1)


if __name__ == "__main__":
    main()
