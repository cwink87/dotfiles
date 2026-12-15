#!/usr/bin/env python3
"""Validate an Agent Skill directory against the Agent Skills specification.

Checks frontmatter, naming, structure, relative links, and fence balance.
Exits non-zero when an error is found; warnings do not fail the run.

Usage: validate_skill.py <skill-dir>
"""

from __future__ import annotations

import os
import re
import sys

NAME_RE = re.compile(r"^[^\W_]+(?:-[^\W_]+)*$", re.UNICODE)
LINK_RE = re.compile(r"\]\(([^)]+)\)")
SPEC_FIELDS = {
    "name",
    "description",
    "license",
    "compatibility",
    "metadata",
    "allowed-tools",
}
CLIENT_FIELDS = {"user-invocable", "disable-model-invocation"}

errors: list[str] = []
warnings: list[str] = []


def err(message: str) -> None:
    errors.append(message)


def warn(message: str) -> None:
    warnings.append(message)


def split_frontmatter(text: str) -> tuple[str | None, str | None]:
    text = text.lstrip("\ufeff").replace("\r\n", "\n").replace("\r", "\n")
    lines = text.split("\n")
    start = 0
    while start < len(lines) and not lines[start].strip():
        start += 1
    if start >= len(lines) or lines[start].strip() != "---":
        return None, None
    for end in range(start + 1, len(lines)):
        if lines[end].strip() == "---":
            return "\n".join(lines[start + 1 : end]), "\n".join(lines[end + 1 :])
    return None, None


def parse_top_level(fm: str) -> dict[str, tuple[str, bool, int]]:
    fields: dict[str, tuple[str, bool, int]] = {}
    for number, line in enumerate(fm.split("\n"), start=1):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if line[0] in " \t":
            continue
        if ":" not in line:
            continue
        key, _, raw = line.partition(":")
        key = key.strip()
        raw = raw.strip()
        quoted = len(raw) >= 2 and raw[0] == raw[-1] and raw[0] in "\"'"
        value = raw[1:-1] if quoted else raw
        fields[key] = (value, quoted, number)
    return fields


def yaml_fields(fm: str) -> dict[str, str] | None:
    try:
        import yaml  # type: ignore
    except ImportError:
        warn("PyYAML is not installed; using line-based frontmatter checks")
        return None
    try:
        data = yaml.safe_load(fm)
    except Exception as exc:  # noqa: BLE001
        err(f"frontmatter is not valid YAML: {exc}")
        return None
    if data is None:
        err("frontmatter is empty")
        return None
    if not isinstance(data, dict):
        err("frontmatter is not a mapping")
        return None
    return {str(k): "" if v is None else str(v) for k, v in data.items()}


def check_frontmatter(skill_dir: str, fm: str) -> None:
    lines = parse_top_level(fm)
    parsed = yaml_fields(fm)

    for key, (value, quoted, number) in lines.items():
        if key not in SPEC_FIELDS and key not in CLIENT_FIELDS:
            warn(
                f"frontmatter line {number}: '{key}' is not in the spec; "
                "put custom fields under metadata"
            )
        if not quoted and ": " in value:
            err(
                f"frontmatter line {number}: unquoted colon in '{key}'; "
                "quote the value or the skill will not load"
            )

    def field_value(key: str) -> str:
        if parsed and parsed.get(key):
            return parsed[key]
        if key in lines:
            return lines[key][0]
        return ""

    name = field_value("name")
    description = field_value("description")

    if not name:
        err("frontmatter: 'name' is required")
    else:
        if len(name) > 64:
            err(f"name: {len(name)} characters, maximum is 64")
        if name != name.lower():
            err("name: must be lowercase")
        if not NAME_RE.fullmatch(name):
            err(
                "name: use letters, digits, and single hyphens only, "
                "with no leading or trailing hyphen"
            )
        base = os.path.basename(os.path.abspath(skill_dir))
        if name != base:
            err(f"name: '{name}' does not match directory '{base}'")

    compatibility = field_value("compatibility")
    if compatibility and len(compatibility) > 500:
        err(f"compatibility: {len(compatibility)} characters, maximum is 500")

    if not description:
        err("frontmatter: 'description' is required")
    else:
        if len(description) > 1024:
            err(f"description: {len(description)} characters, maximum is 1024")
        if "when" not in description.lower():
            warn("description: does not say when to use the skill")
        if re.search(r"<[^>]+>", description):
            warn("description: contains an unfilled placeholder")


def check_body(skill_dir: str, body: str) -> None:
    if not body.strip():
        err("SKILL.md has no body after the frontmatter")
        return

    line_count = len(body.split("\n"))
    if line_count > 500:
        warn(f"body is {line_count} lines; keep SKILL.md under 500 and move detail out")

    fences = sum(1 for line in body.split("\n") if line.strip().startswith("```"))
    if fences % 2:
        err("code fences are unbalanced")

    check_tables(body)
    check_links(skill_dir, body)


def check_tables(body: str) -> None:
    in_code = False
    table: list[str] = []
    for number, line in enumerate(body.split("\n"), start=1):
        if line.strip().startswith("```"):
            in_code = not in_code
            continue
        if in_code:
            continue
        if line.strip().startswith("|"):
            table.append(line)
        elif table:
            widths = {len(row.split("|")) - 2 for row in table}
            if len(widths) > 1:
                err(f"table ending near body line {number} has inconsistent columns")
            table = []


def check_links(skill_dir: str, body: str) -> None:
    for match in LINK_RE.finditer(body):
        target = match.group(1).strip()
        titled = re.match(r'^(\S+)\s+["\'].*$', target)
        if titled:
            target = titled.group(1)
        if not target or target.startswith(("http://", "https://", "mailto:", "#")):
            continue
        if target.startswith("../"):
            err(f"link '{target}' goes above the skill root; keep references one level deep")
            continue
        path = os.path.join(skill_dir, target.split("#", 1)[0])
        if not os.path.exists(path):
            err(f"link '{target}' does not resolve")


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: validate_skill.py <skill-dir>", file=sys.stderr)
        return 2

    skill_dir = sys.argv[1]
    skill_file = os.path.join(skill_dir, "SKILL.md")
    if not os.path.isfile(skill_file):
        print(f"error: {skill_file} not found", file=sys.stderr)
        return 1

    with open(skill_file, encoding="utf-8") as handle:
        content = handle.read()

    fm, body = split_frontmatter(content)
    if fm is None or body is None:
        print("error: SKILL.md must start with YAML frontmatter closed by ---")
        return 1

    check_frontmatter(skill_dir, fm)
    check_body(skill_dir, body)

    print(f"skill: {os.path.basename(os.path.abspath(skill_dir))}")
    for message in errors:
        print(f"  error: {message}")
    for message in warnings:
        print(f"  warning: {message}")
    if not errors and not warnings:
        print("  ok")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
