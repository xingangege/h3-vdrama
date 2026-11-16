"""从分镜 md 提取台词表（配音用）

用法：
  python 配音表.py -Path 分镜.md
  python 配音表.py -Path 分镜.md -Out 配音表.md
"""
import argparse
import io
import os
import re

SEG_RE = re.compile(r"^# 段 ([\d.]+)（(\d+) 秒）(.+)$", re.M)
LINE_RE = re.compile(r"^(\d+)\. (\d\d):(\d\d)\.(\d\d\d) \((S\d)[^)]*\) <d>\[Chinese\] (.+?)</d>", re.M)
VOICE_RE = re.compile(r"\[Voice rule\] (.+?)(?=\n\[|\Z)", re.S)

# 段号+说话人 → 角色名（配角按段内设定）
SPECIAL = {
    ("0", "S6"): "画外男声（同学）",
    ("1", "S5"): "女同学",
    ("5", "S7"): "骑手",
    ("40", "S5"): "快递员（话筒里）",
}
NAME = {"S2": "王亮", "S3": "妈妈"}


def tones(block):
    m = VOICE_RE.search(block)
    if not m:
        return {}
    txt = " ".join(m.group(1).split())
    chunks = re.split(r"\bLine (\d+),", txt)
    out = {}
    for i in range(1, len(chunks) - 1, 2):
        body = re.sub(r"^(his|hers|his voice|her voice)\s*:\s*", "", chunks[i + 1].strip(" .;"))
        out[chunks[i]] = body
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("-Path", required=True)
    ap.add_argument("-Out", default=None)
    a = ap.parse_args()

    t = io.open(a.Path, encoding="utf-8").read()
    segs = [(m.start(), m.group(1), m.group(2), m.group(3).strip()) for m in SEG_RE.finditer(t)]
    if not segs:
        raise SystemExit("没找到段标题（# 段 N（M 秒）标题）")

    rows = []
    for idx, (pos, num, dur, title) in enumerate(segs):
        end = segs[idx + 1][0] if idx + 1 < len(segs) else len(t)
        block = t[pos:end]
        ton = tones(block)
        order = 0
        for m in LINE_RE.finditer(block):
            order += 1
            n, mm, ss, ms, spk, text = m.groups()
            sec = int(mm) * 60 + int(ss) + int(ms) / 1000.0
            role = SPECIAL.get((num, spk)) or NAME.get(spk, spk)
            rows.append((num, sec, role, text.strip(), ton.get(n) or ton.get(str(order)) or ""))

    out = ["# 配音表", "",
           "**时间码是段内时间**。**情绪列来自分镜 `[Voice rule]`。**", "",
           "| 段 | 时间 | 角色 | 台词 | 情绪 |", "|---|---|---|---|---|"]
    for num, sec, role, text, tone in rows:
        out.append("| %s | %02d:%05.2f | %s | %s | %s |"
                   % (num, int(sec // 60), sec % 60, role, text, tone or "—"))
    out.append("")
    out.append("**共 %d 句**" % len(rows))

    dst = a.Out or (os.path.splitext(a.Path)[0] + "_配音表.md")
    io.open(dst, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print("共 %d 句 → %s" % (len(rows), dst))


if __name__ == "__main__":
    main()
