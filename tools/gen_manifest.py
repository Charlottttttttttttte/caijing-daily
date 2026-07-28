#!/usr/bin/env python3
"""gen_manifest.py — 扫描 days/ 下的牌组目录，生成 manifest.json
用法: gen_manifest.py <site根目录>"""
import json, re, sys, pathlib

site = pathlib.Path(sys.argv[1])
days = []
for d in sorted((site / "days").iterdir()):
    m = re.match(r"day(\d+)-(.+)", d.name)
    if not m or not d.is_dir():
        continue
    pages = len(list(d.glob("page-*.webp"))) or len(list(d.glob("page-*.png")))
    if pages:
        days.append({"day": int(m.group(1)), "title": m.group(2), "dir": d.name, "pages": pages})
days.sort(key=lambda x: x["day"])
(site / "manifest.json").write_text(
    json.dumps({"days": days}, ensure_ascii=False, indent=2), encoding="utf-8")
print(f"OK: {len(days)} 天 -> manifest.json")
