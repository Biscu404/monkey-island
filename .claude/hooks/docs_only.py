"""Blocks the docs-writer helper from changing anything but documentation."""
import json, os, re, sys

try:
    data = json.load(sys.stdin)
    path = os.path.abspath(data["tool_input"]["file_path"])
    root = os.path.abspath(os.environ.get("CLAUDE_PROJECT_DIR") or data["cwd"])
    rel = os.path.relpath(path, root).replace("\\", "/").lower()
    rel = re.sub(r"^\.claude/worktrees/[^/]+/", "", rel)
    ok = bool(re.fullmatch(r"(docs/.*|[^/]+)\.md", rel)) and not re.fullmatch(r"(claude|agents)(\.local)?\.md", rel)
except Exception:
    ok = False
if not ok:
    print("Blocked: this helper may only change documentation (docs/**/*.md and top-level .md files).", file=sys.stderr)
    sys.exit(2)
