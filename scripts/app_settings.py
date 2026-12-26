"""Settings of the app under test, from apps/<app>/app.json, for the workflow.

A workflow input that is not empty wins over the file. To test another app: copy apps/anylens/app.json
to apps/<your app>/app.json, change it, and run the workflow with app=<your app>.
Env: APP (folder name) and one variable per key of KEYS, in capitals. Prints key=value for $GITHUB_OUTPUT.
"""
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KEYS = {"source_repo": "", "ref": "", "app_dir": ".", "app_id": "", "framework": "auto",
        "android_build": "", "apk_path": "", "android_personas": "salma,mehdi", "brief": "AGENT_BRIEF.md"}


def settings(app, env, root=ROOT):
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]*", app):
        raise SystemExit("::error::app: use letters, digits, - and _")
    path = root / "apps" / app / "app.json"
    if not path.is_file():
        there = ", ".join(sorted(p.parent.name for p in (root / "apps").glob("*/app.json")))
        raise SystemExit(f"::error::apps/{app}/app.json is missing. Apps here: {there}")
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except ValueError as e:
        raise SystemExit(f"::error::apps/{app}/app.json is not valid JSON: {e}") from None
    unknown = sorted(set(data) - set(KEYS)) if isinstance(data, dict) else ["not an object"]
    if unknown:   # a typing error would silently test something else
        raise SystemExit(f"::error::apps/{app}/app.json: unknown {', '.join(unknown)}. Known: {', '.join(KEYS)}")
    out = {k: (env.get(k.upper()) or data.get(k) or default) for k, default in KEYS.items()}
    bad = [k for k, v in out.items() if not isinstance(v, str) or "\n" in v or "\r" in v]
    if bad:
        raise SystemExit(f"::error::{', '.join(bad)}: one line of text each")
    if not out["app_id"]:
        raise SystemExit(f"::error::apps/{app}/app.json: app_id is missing")
    return out


if __name__ == "__main__":
    print("\n".join(f"{k}={v}" for k, v in settings(os.environ.get("APP", ""), os.environ).items()), file=sys.stdout)
