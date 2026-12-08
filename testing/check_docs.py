#!/usr/bin/env python3
"""check_docs.py: warnings about the user documents of LE2 and LPS2.

The writing rule is the section "How documents are written" of docs/README.md.
This script reports some of what that rule asks a writer to avoid, and some
facts it can check mechanically (links, anchors, menu names, copied examples,
header dates). It warns; it never rewrites a file.

Usage (from the repository root):
    python3 testing/check_docs.py [--quiet] [--stats] [--strict] [files or folders...]
    python3 testing/check_docs.py --self-test

With no file or folder it checks docs/user/**/*.md of this repository and, if
LPS2 is found ($LPS2_DIR, else /lps2), LPS2's docs/user/**/*.md.
Exit status is 0 unless --strict is given and there is a warning.
Standard library only.
"""

import os
import re
import subprocess
import sys
import tempfile
import unicodedata
import urllib.parse
from datetime import date, timedelta

# --- thresholds and word lists (tune here) ----------------------------------

MIN_AVG_WORDS = 14          # warn when words per sentence is below this
MAX_SHORT_PCT = 30          # warn when more than this % of sentences are short
SHORT_SENTENCE_WORDS = 8    # a sentence of this many words or fewer is short
MIN_SENTENCES_FOR_STATS = 10  # too few sentences: no statistics warning
SAME_OPENER_RUN = 3         # this many sentences in a row with the same opener
HEADER_STALE_DAYS = 30      # header date older than the last commit by more
FRACTION_NOUN_WINDOW = 6    # (documentation only: the heuristic below looks
                            #  for punctuation or the end right after "N of M")

# Phrases that explain the source system (or common formats) to its own
# experts: not wanted in a migration guide (files under integrations/).
MIGRATION_GLOSSES = [
    r"zip file is",
    r"is a programming language",
    r"\bJSON is\b",
    r"\bYAML is\b",
]

# Openers compared on their first two words instead of one, so that "The
# translator ... The editor ... The answer ..." is not a run.
ARTICLES = {"the", "a", "an"}

LE2_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
PUBLIC_HOSTS = {"le2.logicalcontracts.com": "le2", "lps2.logicalcontracts.com": "lps2"}


def lps2_root():
    d = os.environ.get("LPS2_DIR") or "/lps2"
    return os.path.abspath(d) if os.path.isdir(os.path.join(d, "docs")) else None


# --- repositories -------------------------------------------------------------

def repo_root_of(path):
    d = os.path.dirname(os.path.abspath(path))
    while True:
        if os.path.exists(os.path.join(d, ".git")):
            return d
        parent = os.path.dirname(d)
        if parent == d:
            return os.path.dirname(os.path.abspath(path))
        d = parent


def repo_kind(root):
    """'lps2' for an LPS2 checkout, 'le2' for anything else."""
    l2 = lps2_root()
    if l2 and os.path.abspath(root) == l2:
        return "lps2"
    if os.path.isdir(os.path.join(root, "lps")) and os.path.isdir(os.path.join(root, "ui")) \
            and not os.path.exists(os.path.join(root, "le_kbs.pl")):
        return "lps2"
    return "le2"


def root_for_kind(kind):
    return lps2_root() if kind == "lps2" else LE2_ROOT


# --- markdown masking ---------------------------------------------------------

FENCE_RE = re.compile(r"^\s*(```+|~~~+)")


def fenced_blocks(lines):
    """[(open_index, close_index)] of the fenced code blocks (0-based)."""
    out, start, mark = [], None, None
    for i, line in enumerate(lines):
        m = FENCE_RE.match(line)
        if not m:
            continue
        if start is None:
            start, mark = i, m.group(1)[0]
        elif m.group(1)[0] == mark:
            out.append((start, i))
            start = None
    if start is not None:
        out.append((start, len(lines) - 1))
    return out


def masked_lines(raw):
    """Two views of the file, line for line:
    nocode -- code blocks and HTML comments blanked, inline code -> CODE;
    prose  -- nocode with headings, tables and the header line blanked too."""
    lines = raw.split("\n")
    code = set()
    for a, b in fenced_blocks(lines):
        code.update(range(a, b + 1))
    text = "\n".join("" if i in code else l for i, l in enumerate(lines))
    # HTML comments, possibly over several lines: blank, keeping the newlines.
    text = re.sub(r"<!--.*?-->", lambda m: re.sub(r"[^\n]", " ", m.group(0)), text, flags=re.S)
    text = re.sub(r"`[^`\n]*`", "CODE", text)
    nocode = text.split("\n")
    prose = []
    for l in nocode:
        s = l.lstrip()
        prose.append("" if s.startswith("|") or s.startswith("#") else l)
    return nocode, prose


def tics_prose(text):
    """The prose of a file exactly as the audits' tics.py takes it."""
    text = re.sub(r"```.*?```", "", text, flags=re.S)
    lines = [l for l in text.split("\n") if not l.lstrip().startswith("|") and not l.startswith("#")]
    t = " ".join(lines)
    t = re.sub(r"`[^`]*`", "CODE", t)
    t = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", t)
    return t


def prose_stats(raw):
    t = tics_prose(raw)
    words = re.findall(r"[A-Za-z']+", t)
    sents = [s.strip() for s in re.split(r"(?<=[.!?])\s+", t) if len(s.split()) >= 2]
    lens = [len(s.split()) for s in sents]
    short = sum(1 for n in lens if n <= SHORT_SENTENCE_WORDS)
    return {
        "words": len(words),
        "sentences": len(sents),
        "avg": round(sum(lens) / max(1, len(lens)), 1),
        "short_pct": round(100 * short / max(1, len(lens))),
    }


# --- sentences with line numbers ---------------------------------------------

LIST_RE = re.compile(r"^\s*(?:[-*+]|\d+[.)])\s+")
NUMBERED_RE = re.compile(r"^\s*\d+[.)]\s+")


def sentences(prose_lines):
    """[(line_no, sentence, numbered_step)] in order. A blank line, a list item
    and a block quote marker start a new run of text."""
    out = []
    buf, buf_line, numbered = [], None, False

    def flush():
        nonlocal buf, buf_line
        if buf:
            text = " ".join(buf)
            # Split, keeping the line on which each sentence starts.
            offsets = []
            pos = 0
            for part, ln in zip(buf, buf_lines):
                offsets.append((pos, ln))
                pos += len(part) + 1
            start = 0
            for m in re.finditer(r"(?<=[.!?])\s+|$", text):
                s = text[start:m.start()].strip()
                if len(s.split()) >= 2:
                    ln = [l for (p, l) in offsets if p <= start][-1]
                    out.append((ln, s, numbered))
                start = m.end()
                if m.end() >= len(text):
                    break
        buf = []

    buf_lines = []
    for i, line in enumerate(prose_lines, 1):
        if not line.strip():
            flush(); buf_lines = []
            continue
        body = re.sub(r"^\s*>\s?", "", line)
        if LIST_RE.match(body):
            flush(); buf_lines = []
            numbered = bool(NUMBERED_RE.match(body))
            body = LIST_RE.sub("", body)
        elif not buf:
            numbered = False
        buf.append(body.strip())
        buf_lines.append(i)
    flush()
    return out


def opener(sentence):
    s = re.sub(r"^[\s*_>\"'“‘(\[]+", "", sentence)
    s = re.sub(r"\]\([^)]*\)", "", s)
    words = re.findall(r"[\w'’-]+", s.lower())
    if not words or words[0] == "code" or words[0][0].isdigit():
        return None  # inline code, or a numbered reference such as "2.1.1"
    if words[0] in ARTICLES and len(words) > 1:
        return words[0] + " " + words[1]
    return words[0]


# --- slugs (the viewers' own rules) ------------------------------------------

def plain_heading(md):
    """docs-extras.js plain(): what a reader sees of a heading."""
    s = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", md)
    s = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", s)
    # Text inside a code span is shown as it is (the browser's textContent),
    # so an HTML-like <name> there stays; outside, a tag is dropped.
    parts = re.split(r"(`+[^`]*`+)", s)
    s = "".join(p.strip("`") if p.startswith("`") else re.sub(r"<[^>]+>", " ", p) for p in parts)
    s = re.sub(r"\*\*|__", "", s)
    s = re.sub(r"(^|\W)[*_](\S[^*_]*?)[*_](?=\W|$)", r"\1\2", s)
    for a, b in (("&nbsp;", " "), ("&amp;", "&"), ("&lt;", "<"), ("&gt;", ">"), ("&quot;", '"'), ("&#39;", "'")):
        s = s.replace(a, b)
    return s


def slug_le2(text):
    """LE2 web_extras/docsview/viewer.html: trim, lowercase, keep letters,
    marks, digits, letter-numbers, connector punctuation, '-' and ' ';
    each space becomes '-'."""
    out = []
    for c in text.strip().lower():
        cat = unicodedata.category(c)
        if c in "- " or cat[0] in "LM" or cat in ("Nd", "Nl", "Pc"):
            out.append(c)
    return "".join(out).replace(" ", "-")


def slug_lps2(text):
    """LPS2 ui/src/docs.js: lowercase, drop [^\\w\\s-] (ASCII \\w), each
    whitespace character becomes '-' (no trim)."""
    s = re.sub(r"[^A-Za-z0-9_\s-]", "", text.lower())
    return re.sub(r"\s", "-", s)


_anchor_cache = {}


def anchors_of(path, kind):
    key = (path, kind)
    if key in _anchor_cache:
        return _anchor_cache[key]
    try:
        raw = open(path, encoding="utf8").read()
    except OSError:
        _anchor_cache[key] = None
        return None
    lines = raw.split("\n")
    code = set()
    for a, b in fenced_blocks(lines):
        code.update(range(a, b + 1))
    slug = slug_lps2 if kind == "lps2" else slug_le2
    seen, anchors, headings = {}, set(), []
    for i, line in enumerate(lines):
        if i in code:
            continue
        m = re.match(r"^(#{1,6})\s+(.+?)\s*#*\s*$", line)
        if m:
            text = plain_heading(m.group(2))
            headings.append(text.strip())
            base = slug(text)
            n = seen.get(base, 0)
            seen[base] = n + 1
            anchors.add(f"{base}-{n}" if n else base)
    for m in re.finditer(r"<a\s+[^>]*(?:id|name)=[\"']([^\"']+)[\"']", raw):
        anchors.add(m.group(1))
    _anchor_cache[key] = (anchors, headings)
    return _anchor_cache[key]


def anchor_ok(anchor, path, kind):
    got = anchors_of(path, kind)
    if got is None:
        return True  # a missing file is reported on its own
    anchors, headings = got
    anchor = urllib.parse.unquote(anchor)
    if anchor in anchors or anchor == "":
        return True
    m = re.match(r"^sec-([\d.]*\d)$", anchor)  # viewer: #sec-17.10 -> heading "17.10 ..."
    if m and kind == "le2":
        num = re.escape(m.group(1))
        return any(re.match(num + r"\.?\s", h) for h in headings)
    return False


# --- UI strings ----------------------------------------------------------------

_ui_cache = {}


def norm_ui(s):
    s = s.replace("&amp;", "&").replace("&nbsp;", " ").replace("’", "'")
    s = re.sub(r"(…|\.\.\.)\s*$", "", s.strip())
    return re.sub(r"\s+", " ", s).strip().lower()


def ui_strings(kind):
    """A lower-case text in which every UI string of the repository occurs."""
    if kind in _ui_cache:
        return _ui_cache[kind]
    root = root_for_kind(kind)
    texts = []
    if root:
        if kind == "le2":
            # The menus' strings, and the system names of the import and
            # export dialogs (the importers' and exporters' descriptions).
            sources = [os.path.join(root, "i18n", "ui.csv"),
                       os.path.join(root, "migration", "le_importers.pl")]
        else:
            sources = [os.path.join(root, "vendor", "le2", "migration", "le_importers.pl")]
            for base in ("ui/src", "ui/static"):
                for d, dirs, files in os.walk(os.path.join(root, base)):
                    dirs[:] = [x for x in dirs if x != "node_modules"]
                    sources += [os.path.join(d, f) for f in files
                                if f.endswith((".js", ".ts", ".html", ".mjs", ".json"))]
            for d, dirs, files in os.walk(root):
                dirs[:] = [x for x in dirs if x not in ("node_modules", ".git", "build", "wasm")]
                if os.path.basename(d) == "i18n":
                    sources += [os.path.join(d, f) for f in files if f.endswith(".csv")]
        for f in sources:
            try:
                texts.append(open(f, encoding="utf8", errors="replace").read())
            except OSError:
                pass
    blob = norm_ui("\n".join(texts)) if texts else None
    if blob is not None:
        blob = blob.replace("\\'", "'")
    _ui_cache[kind] = blob
    return blob


# --- git -------------------------------------------------------------------------

_git_dates = {}


def last_commit_date(path, root):
    """The date of the last commit that changed `path`. One `git log` per
    repository covers its docs/ folder; other files are asked one by one."""
    if root not in _git_dates:
        dates = {}
        try:
            r = subprocess.run(["git", "-c", f"safe.directory={root}", "-C", root, "log",
                                "--format=%x01%cs", "--name-only", "--", "docs"],
                               capture_output=True, text=True, timeout=120)
            current = None
            for line in r.stdout.split("\n") if r.returncode == 0 else []:
                if line.startswith("\x01"):
                    current = line[1:].strip()
                elif line.strip() and current:
                    dates.setdefault(os.path.normpath(line.strip()), current)
        except (OSError, subprocess.SubprocessError):
            pass
        _git_dates[root] = dates
    rel = os.path.normpath(os.path.relpath(path, root))
    if rel in _git_dates[root]:
        return date.fromisoformat(_git_dates[root][rel])
    if rel.startswith("docs" + os.sep):
        return None  # never committed (or no git)
    try:
        r = subprocess.run(["git", "-c", f"safe.directory={root}", "-C", root, "log", "-1",
                            "--format=%cs", "--", os.path.relpath(path, root)],
                           capture_output=True, text=True, timeout=30)
        if r.returncode != 0 or not r.stdout.strip():
            return None
        return date.fromisoformat(r.stdout.strip())
    except (OSError, ValueError, subprocess.SubprocessError):
        return None


# --- the checks ---------------------------------------------------------------------

def check_text(raw, path, root, kind, use_git=True):
    """[(line, kind_of_warning, message)], stats."""
    warns = []
    lines = raw.split("\n")
    nocode, prose = masked_lines(raw)
    rel = os.path.relpath(path, root)
    st = prose_stats(raw)

    def w(line, k, msg):
        warns.append((line, k, msg))

    # Statistics.
    if st["sentences"] >= MIN_SENTENCES_FOR_STATS:
        if st["avg"] < MIN_AVG_WORDS:
            w(0, "short-sentences", f"{st['avg']} words per sentence (under {MIN_AVG_WORDS})")
        if st["short_pct"] > MAX_SHORT_PCT:
            w(0, "short-sentences", f"{st['short_pct']}% of sentences have {SHORT_SENTENCE_WORDS} words or fewer (over {MAX_SHORT_PCT}%)")

    # Header line under the title.
    title = next((i for i, l in enumerate(lines) if re.match(r"^#\s+\S", l)), None)
    header_dates = None
    if title is not None:
        j = title + 1
        while j < len(lines) and not lines[j].strip():
            j += 1
        para = []
        while j < len(lines) and lines[j].strip():
            para.append(lines[j].strip())
            j += 1
        h = " ".join(para)
        if not (re.match(r"^\*[^*].*\*$", h) or re.match(r"^_[^_].*_$", h)) or not ("Kind:" in h or "Status:" in h or re.search(r"\w+\s?:.*·.*\w+\s?:", h)):
            w(title + 2, "header", "no header line (italic Kind/Audience/Status line under the title)")
        else:
            header_dates = [date.fromisoformat(d) for d in re.findall(r"\b(\d{4}-\d{2}-\d{2})\b", h)
                            if _valid_date(d)]
            if use_git and header_dates:
                last = last_commit_date(path, root)
                if last and max(header_dates) < last - timedelta(days=HEADER_STALE_DAYS):
                    w(title + 3, "header", f"header date {max(header_dates)} is more than {HEADER_STALE_DAYS} days older than the last commit ({last})")
    else:
        w(1, "header", "no title (# ...)")

    # Words and phrases, outside code.
    in_integrations = "integrations" + os.sep in rel or rel.startswith("integrations")
    for i, l in enumerate(nocode, 1):
        for m in re.finditer(r"\btells?\b", l):
            w(i, "tells", f"'{m.group(0)}' (say/show/report)")
        for m in re.finditer(r"\b[Rr]efer to\b", l):
            w(i, "refer-to", "'Refer to' (write 'see')")
        for m in re.finditer(r"\b[Dd]o (?:these|the) steps\b", l):
            w(i, "do-these-steps", f"'{m.group(0)}' (write 'follow these steps' or 'To do X:')")
        for m in re.finditer(r"\b[Ww]aits?\b", l):
            w(i, "wait", f"'{m.group(0)}' (a pending expected answer? say how many and why)")
        for m in re.finditer(r"\bfree for\b|\bis free\b|\bare free\b", l, re.I):
            if not re.search(r"\ba free twin\b", l[max(0, m.start() - 2):m.end() + 6], re.I):
                w(i, "free", f"'{m.group(0)}' (available to signed-in visitors, not a price)")
        if in_integrations:
            for g in MIGRATION_GLOSSES:
                for m in re.finditer(g, l, re.I if g.islower() else 0):
                    w(i, "gloss", f"'{m.group(0)}': explains what the expert reader knows")

    # Sentences: Thus, the same opener running.
    sents = sentences(prose)
    for ln, s, _ in sents:
        if re.match(r"^[\s*_]*Thus\b", s):
            w(ln, "thus", "sentence starts with 'Thus'")
    run, run_word, run_line = 0, None, 0
    for ln, s, numbered in sents:
        op = None if numbered else opener(s)
        if op and op == run_word:
            run += 1
            if run == SAME_OPENER_RUN:
                w(run_line, "same-opener", f"{SAME_OPENER_RUN} sentences in a row start with '{op}'")
        else:
            run, run_word, run_line = 1, op, ln

    # Bare fractions in prose (not code, not tables).
    for i, l in enumerate(prose, 1):
        for m in re.finditer(r"(?<![\w.,])(\d[\d,]*) of (\d[\d,]*)(?![\w,]\d)\s*([.,;:!?)\]—–]|$)", l):
            w(i, "bare-fraction", f"'{m.group(1)} of {m.group(2)}' with nothing after it saying what is counted")

    # Bold menu paths.
    ui = ui_strings(kind)
    if ui is not None:
        for i, l in enumerate(nocode, 1):
            for m in re.finditer(r"\*\*([^*\n]+?)\*\*", l):
                b = m.group(1)
                if "▸" not in b and " > " not in b:
                    continue
                parts = [p for p in re.split(r"\s*▸\s*|\s+>\s+", b) if p.strip()]
                if len(parts) < 2:
                    continue
                last = norm_ui(parts[-1])
                # Conservative: a document may name the other IDE's menus.
                other = ui_strings("lps2" if kind == "le2" else "le2") or ""
                if last and last not in ui and last not in other:
                    w(i, "menu", f"'{parts[-1].strip()}' (in **{b}**) is not among the UI strings")

    # Example blocks marked as copied from a file.
    blocks = {a: b for a, b in fenced_blocks(lines)}
    for i, l in enumerate(lines):
        m = re.match(r"^\s*<!--\s*from:\s*(\S+)(?:\s+lines?\s+(\d+)\s*[-–]\s*(\d+))?\s*-->\s*$", l)
        if not m:
            if re.match(r"^\s*<!--\s*from:", l):
                w(i + 1, "example", "cannot read this 'from:' comment (form: <!-- from: path [lines a-b] -->)")
            continue
        j = i + 1
        while j < len(lines) and not lines[j].strip():
            j += 1
        if j not in blocks:
            w(i + 1, "example", "'from:' comment not followed by a code block")
            continue
        src = os.path.join(root, m.group(1))
        if not os.path.isfile(src):
            w(i + 1, "example", f"file not found: {m.group(1)}")
            continue
        want = open(src, encoding="utf8", errors="replace").read().split("\n")
        if m.group(2):
            a, b = int(m.group(2)), int(m.group(3))
            if b > len(want):
                w(i + 1, "example", f"{m.group(1)} has {len(want)} lines, not {b}")
            want = want[a - 1:b]
            first = a
        else:
            first = 1
        got = lines[j + 1:blocks[j]]
        want = [x.rstrip() for x in want]
        got = [x.rstrip() for x in got]
        while want and not want[-1]:
            want.pop()
        while got and not got[-1]:
            got.pop()
        if want != got:
            k = next((k for k in range(max(len(want), len(got)))
                      if k >= len(want) or k >= len(got) or want[k] != got[k]), 0)
            g = got[k] if k < len(got) else "(end of block)"
            f = want[k] if k < len(want) else "(end of file part)"
            w(j + 2 + k, "example", f"differs from {m.group(1)} line {first + k}: block has {g!r}, file has {f!r}")

    # Links and anchors.
    for i, l in enumerate(nocode, 1):
        targets = [m.group(1) for m in re.finditer(r"\]\(\s*<?([^)\s>]+)>?(?:\s+\"[^\"]*\")?\s*\)", l)]
        targets += [m.group(1) for m in re.finditer(r"^\s*\[[^\]]+\]:\s*<?(\S+?)>?(?:\s+\"[^\"]*\")?\s*$", l)]
        for t in targets:
            msg = check_link(t, path, root, kind)
            if msg:
                w(i, "link", msg)
    return warns, st


def _valid_date(d):
    try:
        date.fromisoformat(d)
        return True
    except ValueError:
        return False


def check_link(target, path, root, kind):
    if target.startswith("mailto:"):
        return None
    m = re.match(r"^https?://([^/]+)(/[^?#]*)?(?:\?[^#]*)?(?:#(.*))?$", target)
    if m:
        other = PUBLIC_HOSTS.get(m.group(1))
        p = m.group(2) or ""
        if not other or not p.startswith("/docs/user/"):
            return None
        oroot = root_for_kind(other)
        if not oroot:
            return None
        file = os.path.join(oroot, urllib.parse.unquote(p.lstrip("/")))
        tkind, anchor = other, m.group(3)
        if not os.path.exists(file) and os.path.exists(file + ".md"):
            file += ".md"
    elif re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I):
        return None
    else:
        pth, _, anchor = target.partition("#")
        pth = urllib.parse.unquote(pth.split("?")[0])
        if not pth:
            file, tkind = path, kind
        elif pth.startswith("/") and not pth.startswith("/docs/"):
            return None  # a route of the server (/ide?example=...), not a file
        else:
            base = root if pth.startswith("/") else os.path.dirname(path)
            file = os.path.normpath(os.path.join(base, pth.lstrip("/")))
            tkind = kind
            if not os.path.exists(file) and os.path.exists(file + ".md"):
                file += ".md"
        if not anchor:
            anchor = None
    if not os.path.exists(file):
        return f"link to a missing file: {target}"
    docs_dir = os.path.join(root, "docs", "user") + os.sep
    if (path.startswith(docs_dir) and not os.path.abspath(file).startswith(docs_dir)
            and not re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I)):
        return f"link leaves docs/user/ (the hosted viewer serves only the documents; use the GitHub URL): {target}"
    if anchor and file.endswith(".md") and not anchor_ok(anchor, file, tkind):
        return f"no heading for the anchor: {target}"
    return None


# --- driver -----------------------------------------------------------------------

def collect(args):
    files = []
    if not args:
        args = [os.path.join(LE2_ROOT, "docs", "user")]
        if lps2_root():
            args.append(os.path.join(lps2_root(), "docs", "user"))
    for a in args:
        if os.path.isdir(a):
            for d, dirs, fs in os.walk(a):
                dirs.sort()
                files += [os.path.join(d, f) for f in sorted(fs) if f.endswith(".md")]
        elif os.path.isfile(a):
            files.append(a)
        else:
            print(f"check_docs: no such file or folder: {a}", file=sys.stderr)
    return files


def display(path):
    p = os.path.abspath(path)
    return os.path.relpath(p) if p.startswith(os.getcwd() + os.sep) else p


def main(argv):
    quiet = "--quiet" in argv
    show_stats = "--stats" in argv
    strict = "--strict" in argv
    if "--self-test" in argv:
        return self_test()
    if "-h" in argv or "--help" in argv:
        print(__doc__)
        return 0
    args = [a for a in argv if not a.startswith("--")]
    files = collect(args)
    totals, per_file, table = {}, [], []
    for f in files:
        root = repo_root_of(f)
        kind = repo_kind(root)
        raw = open(f, encoding="utf8", errors="replace").read()
        warns, st = check_text(raw, os.path.abspath(f), root, kind)
        table.append((display(f), st, len(warns)))
        per_file.append((f, len(warns)))
        for _, k, _ in warns:
            totals[k] = totals.get(k, 0) + 1
        if warns:
            print(f"{display(f)}  ({st['words']} words, {st['avg']} words/sentence, {st['short_pct']}% short): {len(warns)} warning(s)")
            for ln, k, msg in sorted(warns):
                print(f"  {ln if ln else '-':>5}  {k}: {msg}")
        elif not quiet:
            print(f"{display(f)}: ok")
    if show_stats:
        print()
        print(f"{'file':60} {'words':>6} {'sents':>6} {'avg':>5} {'short%':>6} {'warn':>5}")
        for name, st, n in table:
            print(f"{name[-60:]:60} {st['words']:>6} {st['sentences']:>6} {st['avg']:>5} {st['short_pct']:>6} {n:>5}")
    n = sum(totals.values())
    kinds = ", ".join(f"{k} {v}" for k, v in sorted(totals.items(), key=lambda kv: -kv[1]))
    print(f"check_docs: {len(files)} files, {sum(1 for _, c in per_file if c)} with warnings, "
          f"{n} warnings" + (f" ({kinds})" if kinds else ""))
    return 1 if strict and n else 0


# --- self-test ----------------------------------------------------------------------

GOOD = """# A good page

*Kind: guide · Audience: users · Status: current (checked 2026-12-08)*

## Opening the example

When you open the example, the editor shows the program and its scenarios, so that you can run each query at once and read its answer.
The twins gave the same answer as the Catala interpreter for all 129 expected answers of the nine programs, which were checked on 22 August 2026.
Use **File ▸ Open example from server…** to find it, and see [the opening section](#opening-the-example) or [the other page](other.md#a-heading).

<!-- from: src/prog.le lines 2-3 -->
```
line two
line three
```

```
Thus code is not prose. It waits. 3 of 4.
```
"""

BAD = """# A bad page

Thus the page starts. The translator reads. The translator writes. The translator waits.
It tells the result. Refer to the guide. Do these steps: open it. The tool is free for you.
In total, 129 of 129. Twelve answers wait. JSON is a format. Catala is a programming language.
Use **File ▸ Open copy from server…** and see [nowhere](missing.md) and [here](#no-such-heading) and [there](other.md#wrong).

<!-- from: src/prog.le lines 2-3 -->
```
line two
line 3
```

<!-- from: src/absent.le -->
```
x
```
"""

OTHER = """# Other

## A heading

Text.
"""

PROG = "line one\nline two\nline three\n"


def self_test():
    ok = True
    with tempfile.TemporaryDirectory() as d:
        os.makedirs(os.path.join(d, "src"))
        os.makedirs(os.path.join(d, "integrations"))
        open(os.path.join(d, "src", "prog.le"), "w").write(PROG)
        open(os.path.join(d, "integrations", "other.md"), "w").write(OTHER)

        def run(text, name):
            p = os.path.join(d, "integrations", name)
            open(p, "w").write(text)
            return check_text(text, p, d, "le2", use_git=False)[0]

        good = run(GOOD, "good.md")
        if good:
            ok = False
            print("FAIL good page has warnings:")
            for x in good:
                print("   ", x)
        bad = run(BAD, "bad.md")
        kinds = {k for _, k, _ in bad}
        expected = {"thus", "same-opener", "wait", "tells", "refer-to", "do-these-steps", "free",
                    "bare-fraction", "gloss", "menu", "link", "example", "header"}
        missing = expected - kinds
        if missing:
            ok = False
            print("FAIL bad page: no warning of kind", sorted(missing))
        links = [m for _, k, m in bad if k == "link"]
        if len(links) != 3:
            ok = False
            print("FAIL bad page: expected 3 link warnings, got", links)
        examples = [m for _, k, m in bad if k == "example"]
        if not any("line 3" in m for m in examples) or not any("not found" in m for m in examples):
            ok = False
            print("FAIL bad page: example warnings", examples)
    # Slugs, as the two viewers make them.
    for f, text, want in ((slug_le2, "Step 3. A checking script (M)", "step-3-a-checking-script-m"),
                          (slug_le2, "Ações à vista", "ações-à-vista"),
                          (slug_lps2, "Ações à vista", "aes--vista"),
                          (slug_le2, "*System* and `LE`", None)):
        got = f(plain_heading(text)) if want is None else f(text)
        if want is None:
            want = "system-and-le"
        if got != want:
            ok = False
            print(f"FAIL {f.__name__}({text!r}) = {got!r}, expected {want!r}")
    print("check_docs self-test:", "OK" if ok else "FAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
