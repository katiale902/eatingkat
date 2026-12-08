#!/usr/bin/env python3
"""Render milestone progress from repository evidence and live GitHub check status."""
import json
import os
import subprocess
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
CONFIG = json.loads((ROOT / "progress/milestones.json").read_text(encoding="utf-8"))
OUTPUT = ROOT / "progress/STATUS.md"
REPO = os.getenv("GITHUB_REPOSITORY", "katiale902/eatingkat")
BRANCH = os.getenv("PROGRESS_REF", "main")
TOKEN = os.getenv("GH_TOKEN", os.getenv("GITHUB_TOKEN", ""))


def api_json(path):
    request = Request(
        f"https://api.github.com/repos/{REPO}/{path}",
        headers={
            "Accept": "application/vnd.github+json",
            "User-Agent": "eatingkat-progress",
            **({"Authorization": f"Bearer {TOKEN}"} if TOKEN else {}),
        },
    )
    try:
        with urlopen(request, timeout=12) as response:
            return json.load(response)
    except (HTTPError, URLError, TimeoutError, ValueError) as error:
        print(f"Unavailable API data for {path}: {error}")
        return None


def evidence_paths():
    if os.getenv("PROGRESS_LOCAL_ONLY") == "1":
        return {str(path.relative_to(ROOT)) for path in ROOT.rglob("*") if path.is_file()}
    tree = api_json(f"git/trees/{BRANCH}?recursive=1")
    if not tree or tree.get("truncated", False):
        return None
    return {entry["path"] for entry in tree.get("tree", []) if entry.get("type") == "blob"}


def checks():
    # A report-only bot commit does not invalidate the tested source tree.
    revision = subprocess.check_output(["git", "log", "-1", "--format=%H", "--", ".", ":(exclude)progress/STATUS.md"], cwd=ROOT, text=True).strip()
    runs = api_json(f"actions/workflows/swift-core.yml/runs?branch={BRANCH}&head_sha={revision}&per_page=10")
    if not runs:
        return {}
    results = {}
    for run in runs.get("workflow_runs", []):
        if run.get("head_branch") != BRANCH or run.get("head_sha") != revision:
            continue
        # Do not treat a queued or failed run as a pass; newest matching run wins.
        jobs = api_json(f"actions/runs/{run['id']}/jobs")
        if jobs is None:
            return {}
        names = {"Portable domain tests": "unit-tests", "iOS Simulator build and meal diary test": "ios-build"}
        for job in jobs.get("jobs", []):
            key = names.get(job.get("name"))
            if key:
                results[key] = job.get("status") == "completed" and job.get("conclusion") == "success"
        break
    return results


def compute(paths, check_results):
    rows = []
    earned = 0
    for milestone in CONFIG["milestones"]:
        evidence = milestone["evidence"]
        present = paths is not None and all(path in paths for path in evidence)
        check = milestone.get("requiredCheck")
        approved = present and (check is None or check_results.get(check, False))
        if approved:
            earned += milestone["weight"]
        rows.append((milestone, approved, present, check))
    return earned, rows


def render(earned, rows, source, paths=None):
    bar_length = 20
    filled = round(bar_length * earned / 100)
    bar = "█" * filled + "░" * (bar_length - filled)
    lines = [
        "# Eating Kat — live project progress",
        "",
        "> Automatic snapshot from GitHub evidence. It measures completed deliverables, not medical validation or the percentage of engineering effort spent.",
        "",
        f"## {earned}% complete",
        "",
        f"`{bar}` **{earned}/100 weighted points**",
        "",
        f"Source: `{source}`. Updated on every scheduled GitHub Actions run and when the main branch changes.",
        "",
        "| Deliverable | Weight | Status |",
        "| --- | ---: | --- |",
    ]
    for milestone, approved, present, check in rows:
        status = "Completed" if approved else (
            "Pending successful CI" if present and check else "Not complete"
        )
        lines.append(f"| {milestone['title']} | {milestone['weight']}% | {status} |")
    lines += [
        "",
        "## Interpretation",
        "",
        "- A checkmark is earned only when all named evidence exists on `main`, plus any required successful workflow.",
        "- File existence alone is only a proxy for readiness. Reviewed functionality, privacy controls and iOS device verification remain essential.",
        "- Proposed files in open pull requests do not increase published completion until merged.",
        "- The CI and iOS-build checks intentionally stay incomplete if GitHub cannot verify them.",
        "",
        "View the [milestone criteria](milestones.json) and [GitHub Actions](../.github/workflows/progress.yml).",
        "",
    ]
    if paths and {"prototype/index.html", "Sources/EatingKatUI/DiaryComponents.swift", "progress/REVIEW.md"} <= paths:
        lines += [
            "## Prototype review",
            "",
            "See [the UI kit and browser prototype review](REVIEW.md). The production score is calculated separately.",
            "",
        ]
    return "\n".join(lines)


def main():
    paths = evidence_paths()
    if paths is None:
        raise SystemExit("Evidence unavailable; preserving previous report.")
    score, rows = compute(paths, checks())
    content = render(score, rows, BRANCH, paths)
    OUTPUT.write_text(content, encoding="utf-8")
    print(f"Eating Kat progress: {score}%")
    print(content)


if __name__ == "__main__":
    main()
