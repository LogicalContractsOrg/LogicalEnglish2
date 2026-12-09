#!/usr/bin/env python3
"""Refresh the example blocks of user documents after their twins were rebuilt.

    python3 tools/refresh_doc_examples.py [--rev HEAD] docs/user/integrations/rulespec.md ...

A block marked `<!-- from: <path> lines a-b -->` is a copy of those lines of a
file (testing/check_docs.py checks it). When the file has changed since <rev>
(git), the block's range is carried over to the file as it is now, through a
line-by-line diff of the two versions, and the block is copied again with its
new range. A block without a range is the whole file, copied again. Prints
what it changed; the prose around a block is not touched, so read the result
(MigrationsRenewalPlan §8, step 4.5: a translator's guide quotes its twins).
"""
import difflib, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FROM = re.compile(r"^(\s*<!--\s*from:\s*)(\S+)(?:(\s+lines?\s+)(\d+)\s*[-–]\s*(\d+))?(\s*-->\s*)$")


def repo_root(doc):
    """The repository a document is in: the folder above its docs/."""
    d = os.path.dirname(os.path.abspath(doc))
    while d != "/" and os.path.basename(d) != "docs":
        d = os.path.dirname(d)
    return os.path.dirname(d) if d != "/" else ROOT


def git_show(root, rev, path):
    try:
        return subprocess.run(["git", "-c", "safe.directory=" + root, "-C", root, "show", f"{rev}:{path}"],
                              capture_output=True, text=True, check=True).stdout.split("\n")
    except subprocess.CalledProcessError:
        return None


def map_range(old, new, a, b):
    """Lines a..b (1-based) of old, as a range of new."""
    sm = difflib.SequenceMatcher(None, old, new, autojunk=False)

    def at(i, end):
        for tag, i1, i2, j1, j2 in sm.get_opcodes():
            if i1 <= i < i2 or (i == i2 and end and i1 < i2):
                if tag == "equal":
                    return j1 + (i - i1)
                return j2 if end else j1
        return len(new)
    s = at(a - 1, False)
    e = at(b, True)
    return s + 1, max(e, s + 1)


def paragraphs(lines):
    n, inside = 0, False
    for x in lines:
        if x.strip() and not inside:
            n += 1; inside = True
        elif not x.strip():
            inside = False
    return n


def locate(block, new, near):
    """The block's place in the file now: its first non-blank line, found
    (the nearest to its old place), and as many paragraphs as it had."""
    body = [x.rstrip() for x in block]
    lead = 0
    while lead < len(body) and not body[lead].strip():
        lead += 1
    if lead == len(body):
        return None
    first = body[lead]
    hits = [j for j, x in enumerate(new) if x.rstrip() == first]
    if not hits:
        return None
    j = min(hits, key=lambda h: abs(h - (near - 1 + lead)))
    want = paragraphs(body)
    e, seen, inside = j, 0, False
    while e < len(new):
        if new[e].strip() and not inside:
            seen += 1; inside = True
            if seen > want:
                break
        elif not new[e].strip():
            inside = False
        e += 1
    while e > j and not new[e - 1].strip():
        e -= 1
    return j + 1 - lead, e


def refresh(doc, rev):
    root = repo_root(doc)
    lines = open(doc, encoding="utf8").read().split("\n")
    out, i, changed = [], 0, 0
    while i < len(lines):
        m = FROM.match(lines[i])
        if not m:
            out.append(lines[i]); i += 1; continue
        path = m.group(2)
        src = os.path.join(root, path)
        j = i + 1
        while j < len(lines) and not lines[j].strip():
            j += 1
        if not os.path.isfile(src) or j >= len(lines) or not lines[j].lstrip().startswith("```"):
            out.append(lines[i]); i += 1; continue
        k = j + 1
        while k < len(lines) and not lines[k].lstrip().startswith("```"):
            k += 1
        new = open(src, encoding="utf8", errors="replace").read().split("\n")
        block = lines[j + 1:k]
        if m.group(4):
            a, b = int(m.group(4)), int(m.group(5))
            want = [x.rstrip() for x in new[a - 1:b]]
            if [x.rstrip() for x in block] == want:
                out.extend(lines[i:k + 1]); i = k + 1; continue
            found = locate(block, new, a)
            if found:
                a2, b2 = found
            else:
                old = git_show(root, rev, path)
                if old is None:
                    out.extend(lines[i:k + 1]); i = k + 1; continue
                a2, b2 = map_range(old, new, a, b)
            body = new[a2 - 1:b2]
            while body and not body[-1].strip():
                body.pop(); b2 -= 1
            marker = f"{m.group(1)}{path}{m.group(3)}{a2}-{b2}{m.group(6)}"
            print(f"{doc}:{i + 1}: {path} lines {a}-{b} -> {a2}-{b2}")
        else:
            body = new[:]
            while body and not body[-1].strip():
                body.pop()
            if [x.rstrip() for x in block] == [x.rstrip() for x in body]:
                out.extend(lines[i:k + 1]); i = k + 1; continue
            marker = lines[i]
            print(f"{doc}:{i + 1}: {path} copied again")
        out.append(marker)
        out.extend(lines[i + 1:j + 1])
        out.extend(body)
        out.append(lines[k])
        changed += 1
        i = k + 1
    if changed:
        open(doc, "w", encoding="utf8").write("\n".join(out))
    return changed


if __name__ == "__main__":
    args = sys.argv[1:]
    rev = "HEAD"
    if args[:1] == ["--rev"]:
        rev, args = args[1], args[2:]
    n = sum(refresh(d, rev) for d in args)
    print(f"{n} block(s) refreshed")
