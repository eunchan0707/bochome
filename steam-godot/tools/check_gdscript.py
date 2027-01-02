#!/usr/bin/env python3
"""Static sanity checker for steam-godot/scripts/Main.gd (Godot 4.3 GDScript).
Checks: tab indentation, balanced brackets outside strings/comments, res:// loads exist,
Godot-3-only syntax, duplicate function definitions, and that every _helper called or
member _var referenced is actually defined. Run: python3 tools/check_gdscript.py
"""
import os
import re
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
GD = os.path.join(ROOT, "scripts", "Main.gd")
errors = []
warnings = []


def strip_code(line):
    """Remove strings and trailing comments, return code part for bracket/brace scanning."""
    out = []
    i = 0
    n = len(line)
    in_str = None
    while i < n:
        c = line[i]
        if in_str:
            if c == "\\":
                i += 2
                continue
            if c == in_str:
                in_str = None
            out.append(" ")
        else:
            if c in ('"', "'"):
                in_str = c
                out.append(" ")
            elif c == "#":
                break
            else:
                out.append(c)
        i += 1
    return "".join(out)


src = open(GD, encoding="utf-8").read()
lines = src.split("\n")

# 1) indentation + bracket balance + string close
depth = {"(": 0, "[": 0, "{": 0}
pairs = {")": "(", "]": "[", "}": "{"}
for ln, raw in enumerate(lines, 1):
    if raw.strip() == "":
        continue
    m = re.match(r"^([ \t]+)", raw)
    if m and " " in m.group(1):
        errors.append(f"{ln}: space character in leading indentation: {raw[:40]!r}")
    # odd number of unescaped double quotes on a non-triple line
    code = strip_code(raw)
    stripped = raw
    # scan brackets
    in_str = None
    i = 0
    while i < len(stripped):
        c = stripped[i]
        if in_str:
            if c == "\\":
                i += 2
                continue
            if c == in_str:
                in_str = None
        else:
            if c in ('"', "'"):
                in_str = c
            elif c == "#":
                break
            elif c in "([{":
                depth[c] += 1
            elif c in ")]}":
                depth[pairs[c]] -= 1
                if depth[pairs[c]] < 0:
                    errors.append(f"{ln}: unmatched {c}")
        i += 1
    if in_str:
        errors.append(f"{ln}: unterminated string")
if any(v != 0 for v in depth.values()):
    errors.append(f"unbalanced brackets at EOF: {depth}")

# 2) res:// load paths
for m in re.finditer(r'res://([A-Za-z0-9_./-]+)', src):
    rel = m.group(1)
    if not os.path.exists(os.path.join(ROOT, rel)):
        errors.append(f"missing resource: res://{rel}")
for m in re.finditer(r'load\("(res://[^"]+)"\)', src):
    pass

# 3) Godot-3-only syntax / API
godot3_patterns = [
    r"\bonready\b", r"\bKinematicBody\b", r"\bSpatial\b", r"\bPoolStringArray\b", r"\bPoolVector3Array\b",
    r"\bconnect\(\s*\"", r"\.instance\(\)", r"\bOS\.window_", r"set_global_transform\(", r"\bYSort\b",
    r"\bRawArray\b", r"\bFuncRef\b", r"\bFile\.new\(", r"\bDirectory\.new\(",
]
for pat in godot3_patterns:
    for m in re.finditer(pat, src):
        ln = src.count("\n", 0, m.start()) + 1
        errors.append(f"{ln}: Godot-3 pattern {pat}")

# 4) function definitions, duplicates
func_re = re.compile(r"^(\t*)func\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(", re.M)
defs = {}
for m in func_re.finditer(src):
    name = m.group(2)
    ln = src.count("\n", 0, m.start()) + 1
    ind = len(m.group(1))
    key = (name, ind == 0)
    if ind == 0:
        if name in defs:
            errors.append(f"{ln}: duplicate top-level func {name} (first at {defs[name]})")
        defs[name] = ln
top_funcs = set(defs.keys())

# member vars at class level (indent 0 or 1 tab? class-level vars have no indent; inner class vars are inside class)
member_vars = set()
for m in re.finditer(r"^var\s+([A-Za-z_][A-Za-z0-9_]*)", src, re.M):
    member_vars.add(m.group(1))
consts = set(re.findall(r"^const\s+([A-Za-z_][A-Za-z0-9_]*)", src, re.M))

# calls to _helpers
builtin_virtual = {"_init", "_ready", "_process", "_physics_process", "_input", "_unhandled_input",
                   "_notification", "_draw", "_exit_tree", "_enter_tree", "_gui_input", "_integrate_forces"}
for m in re.finditer(r"(?<![A-Za-z0-9_.])(_[a-z][A-Za-z0-9_]*)\s*\(", src):
    name = m.group(1)
    ln = src.count("\n", 0, m.start()) + 1
    # skip if this is a definition line
    line_start = src.rfind("\n", 0, m.start()) + 1
    prefix = src[line_start:m.start()]
    if re.search(r"\bfunc\s+$", prefix):
        continue
    if name in builtin_virtual:
        continue
    if name not in top_funcs:
        errors.append(f"{ln}: call to undefined helper {name}()")

# member variable references (underscore names) must be declared somewhere at class level or in inner classes
inner_vars = set(re.findall(r"^\tvar\s+([A-Za-z_][A-Za-z0-9_]*)", src, re.M))
inner_vars |= set(re.findall(r"\bfor\s+(_[A-Za-z0-9_]+)\s+in\b", src))
inner_vars |= set(re.findall(r"\bfunc\s+[A-Za-z0-9_]+\(([^)]*)\)", src)[0] if False else [])
for fm in re.finditer(r"\bfunc\s+[A-Za-z0-9_]+\(([^)]*)\)", src):
    for pm in re.finditer(r"([A-Za-z_][A-Za-z0-9_]*)\s*[:=]", fm.group(1)):
        inner_vars.add(pm.group(1))
for m in re.finditer(r"(?<![A-Za-z0-9_.])(_[a-z][A-Za-z0-9_]*)\b(?!\s*\()", src):
    name = m.group(1)
    ln = src.count("\n", 0, m.start()) + 1
    if name in ("_init",):
        continue
    if name not in member_vars and name not in inner_vars and name not in top_funcs:
        errors.append(f"{ln}: reference to undeclared _member {name}")

# 5) assignment to undefined bare identifiers that look like our snake_case vars is skipped (too noisy)
# 6) keyword sanity
for kw in ["elif", "func", "match", "pass"]:
    pass

if warnings:
    print("WARNINGS:")
    for w in warnings:
        print("  -", w)
if errors:
    print(f"FAILED with {len(errors)} error(s):")
    for e in errors[:120]:
        print("  -", e)
    sys.exit(1)
print(f"OK: {len(lines)} lines, {len(top_funcs)} top-level funcs, {len(member_vars)} member vars, 0 static errors")
