"""The report of a collected run in Darija: one page to open in a browser, the worst problem first, each
with its screenshot. No model is called: the testers write the Darija texts themselves (the findings.json
of briefs/anylens.md and AGENT_BRIEF.md). An issue without them is shown with its English title.

The same problem reported by both testers is shown once, merged as in SUMMARY.md (scripts/triage.py).
Usage: python3 scripts/rapport.py <collected_run_dir>     writes <collected_run_dir>/RAPPORT.html
"""
import base64
import html
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import summarize  # noqa: E402

LEVEL = {"blocker": "كيحبس كلشي", "major": "كبير", "minor": "صغير", "cosmetic": "غير ف الشكل"}
PROOF = {"crash": "التطبيق طاح، وAndroid سجلها", "none": "بلا تصويرة: تأكد منو قبل ما تصلحو"}
STYLE = """
:root{color-scheme:light dark;--bg:#fff;--card:#f3f5f9;--text:#12151c;--soft:#566074;--blue:#0b57ff}
@media(prefers-color-scheme:dark){:root{--bg:#13151b;--card:#1d2129;--text:#f1f3f7;--soft:#a3acbd;--blue:#7fdcf5}}
body{margin:0;background:var(--bg);color:var(--text);font:17px/1.75 "Segoe UI",Tahoma,sans-serif}
main{max-width:860px;margin:auto;padding:32px 20px 64px}h1{font-size:30px;margin:0 0 4px}h2{font-size:20px;margin:0 0 8px}
p{margin:0 0 10px}.soft{color:var(--soft)}section{background:var(--card);border-radius:16px;padding:20px;margin:20px 0;display:flow-root}
img{float:left;margin-right:20px;max-width:230px;max-height:460px;border-radius:10px}bdi{unicode-bidi:isolate}
b.level{color:var(--blue)}@media(max-width:640px){img{float:none;margin:0;max-width:100%}}"""


def esc(x):
    return html.escape(summarize.text(x))


def picture(root, folder, shots):
    """The first cited screenshot that exists, inside the page. The agent wrote the names: only NN is taken."""
    for shot in shots:
        m = re.search(r"\d{1,3}", str(shot))
        f = summarize._regular_under(root, folder / f"{m.group().zfill(2)}.png") if m else None
        if f:
            data = base64.b64encode(f.read_bytes()).decode()
            return f'<img alt="{esc(folder.name)} {m.group()}" src="data:image/png;base64,{data}">'
    return ""


def page(run_dir):
    root = Path(run_dir)
    raw, folders, opinions = [], {}, []
    for persona, data, folder in summarize.per_persona(root, folders=True):   # the order of summarize.load
        folders[persona] = folder
        issues = data.get("issues")
        raw += [i for i in issues if isinstance(i, dict)] if isinstance(issues, list) else []
        score = summarize.number(data.get("score"))
        opinions.append(f'<p><bdi>{esc(persona)}</bdi>{"" if score is None else f": {score:g}/10"}. {esc(data.get("opinion_darija"))}</p>')
    findings, _ = summarize.load(root)
    rows = []
    for g in summarize.group_by_words(findings):
        fs = sorted((findings[i - 1] for i in g["ids"]), key=lambda f: summarize.ORDER.get(f["severity"], 9))
        rows.append({"title": g["title"], "sev": fs[0]["severity"], "evidence": summarize.backed(fs)[0], "fs": fs,
                     "personas": sorted({f["persona"] for f in fs})})
    rows.sort(key=summarize.rank)
    out = []
    for n, r in enumerate(rows, 1):
        said = next((raw[f["id"] - 1] for f in r["fs"] if summarize.text(raw[f["id"] - 1].get("darija"))), {})
        img = next(filter(None, (picture(root, folders[f["persona"]], f["shots"]) for f in r["fs"])), "")
        lines = [f'<h2>{n}. {esc(said.get("darija")) or "<bdi>" + esc(r["title"]) + "</bdi>"}</h2>',
                 f'<p><b class="level">{LEVEL.get(r["sev"], esc(r["sev"]))}</b> <span class="soft">{PROOF.get(r["evidence"], "")}</span></p>']
        lines += [f"<p>{label}: {esc(said.get(key))}</p>" for key, label in (("steps_darija", "كيفاش تشوفو"), ("fix_darija", "شنو يتبدل")) if summarize.text(said.get(key))]
        lines.append(f'<p class="soft">لقاه: <bdi>{esc(", ".join(r["personas"]))}</bdi></p>')
        if said:
            lines.append(f'<p class="soft"><bdi>{esc(r["title"])}</bdi></p>')
        out.append(f'<section>{img}{"".join(lines)}</section>')
    lost = [f'<p><bdi>{esc(f["persona"])}</bdi> ما كملش التجربة (<bdi>{esc(f["agent"]["ended"])}</bdi>)، يعني التقرير ديالو ناقص.</p>'
            for f in summarize.load_facts(root) if f["agent"].get("ended") not in (None, "ok")]
    head = f"المشاكل اللي لقاو المختبرين: {len(rows)}. أخطر واحد هو الأول." if rows else "ما لقاو حتى مشكل."
    return ('<!doctype html><html lang="ary" dir="rtl"><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
            f"<title>تقرير المختبرين</title><style>{STYLE}</style><main><h1>تقرير المختبرين</h1><p>{head}</p>"
            '<p class="soft">المختبرين هوما AI، وكيقدرو يغلطو: شوف التصويرة قبل ما تصلح.</p>'
            f'{"".join(lost)}{"".join(out)}<h2>الرأي ديالهم</h2>{"".join(opinions) or "<p>ما وصل حتى رأي.</p>"}</main></html>')


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    to = Path(sys.argv[1]) / "RAPPORT.html"
    to.write_text(page(sys.argv[1]), encoding="utf-8")
    print(f"Rapport: {to}")
