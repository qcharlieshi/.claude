#!/usr/bin/env python3
"""Trim gstack SKILL.md descriptions to single lines after upgrade.

Maps each skill name to a short description. Multi-line YAML descriptions
are replaced with a single quoted line. Skills not in the map are skipped
(they keep whatever description they have).
"""
import os, re, glob

SKILLS_DIR = os.path.expanduser("~/.claude/skills")

TRIMMED = {
    "gstack": "Headless browser for QA testing and site dogfooding.",
    "gstack-autoplan": "Auto-review pipeline: CEO, design, and eng review sequentially.",
    "gstack-benchmark": "Performance regression detection with Core Web Vitals.",
    "gstack-browse": "Headless browser: navigate, interact, screenshot, verify page state.",
    "gstack-canary": "Post-deploy canary monitoring for errors and regressions.",
    "gstack-careful": "Safety guardrails for destructive commands.",
    "gstack-codex": "OpenAI Codex CLI wrapper for code review and challenge.",
    "gstack-connect-chrome": "Launch real Chrome controlled by gstack.",
    "gstack-cso": "Security audit: secrets, dependencies, CI/CD, OWASP, STRIDE.",
    "gstack-design-consultation": "Design system consultation and DESIGN.md creation.",
    "gstack-design-html": "Generate production HTML/CSS from approved AI mockups.",
    "gstack-design-review": "Visual QA: find and fix spacing, hierarchy, and consistency issues.",
    "gstack-design-shotgun": "Generate multiple AI design variants for comparison.",
    "gstack-document-release": "Update docs to match what shipped.",
    "gstack-freeze": "Restrict file edits to a specific directory.",
    "gstack-guard": "Full safety mode: destructive warnings + directory-scoped edits.",
    "gstack-investigate": "Systematic debugging with root cause investigation.",
    "gstack-land-and-deploy": "Merge PR, wait for CI, verify production health.",
    "gstack-learn": "Manage project learnings across sessions.",
    "gstack-office-hours": "YC Office Hours: startup or builder mode brainstorming.",
    "gstack-plan-ceo-review": "CEO/founder-mode plan review.",
    "gstack-plan-design-review": "Designer plan review: rate dimensions 0-10.",
    "gstack-plan-eng-review": "Eng manager plan review: architecture and edge cases.",
    "gstack-qa": "QA test a web app and fix bugs found.",
    "gstack-qa-only": "QA test a web app, report only, no fixes.",
    "gstack-retro": "Weekly engineering retrospective with trend tracking.",
    "gstack-review": "Pre-landing PR review for structural issues.",
    "gstack-setup-browser-cookies": "Import browser cookies for authenticated QA testing.",
    "gstack-setup-deploy": "Configure deployment settings for /land-and-deploy.",
    "gstack-ship": "Ship workflow: test, review, bump version, create PR.",
    "gstack-unfreeze": "Clear the freeze boundary, allow edits everywhere.",
    "gstack-upgrade": "Upgrade gstack to the latest version.",
}


def trim_skill(skill_md, name):
    if name not in TRIMMED:
        return False
    with open(skill_md) as f:
        content = f.read()

    new_desc = TRIMMED[name]
    target = f'description: "{new_desc}"\n'

    # Already trimmed?
    if target.rstrip() in content:
        return False

    # Replace multi-line description (description: |\n  line\n  line\n...)
    new_content = re.sub(
        r"description:\s*[|>]?\s*\n((?:\s+.+\n)*)", target, content, count=1
    )

    # Replace single-line description if no multi-line match
    if new_content == content:
        new_content = re.sub(
            r'description:\s*"[^"]*"', f'description: "{new_desc}"', content, count=1
        )

    if new_content != content:
        with open(skill_md, "w") as f:
            f.write(new_content)
        return True
    return False


changed = 0
patterns = [
    os.path.join(SKILLS_DIR, "gstack*/SKILL.md"),
    os.path.join(SKILLS_DIR, "gstack/SKILL.md"),
]
for pattern in patterns:
    for skill_md in sorted(glob.glob(pattern)):
        name = os.path.basename(os.path.dirname(skill_md))
        if trim_skill(skill_md, name):
            changed += 1

if changed:
    print(f"Trimmed {changed} gstack skill descriptions")
