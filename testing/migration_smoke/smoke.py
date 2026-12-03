#!/usr/bin/env python3
"""The migration smoke test: each system's small file opened on a running server, then
written in every format that server offers for it, and each result opened again.

    python3 testing/migration_smoke/smoke.py [--le2 URL] [--lps2 URL] [--only id,id] [--json FILE]

It talks to the servers as the editors do (LE2's /leapi, LPS2's /lpsapi), so it checks
the whole door: the upload, the translator, the loaded program, the export menu, the
exporter, and the way back. Read testing/migration_smoke/README.md first.
Standard library only.
"""
import argparse, base64, io, json, os, re, sys, time, urllib.request, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
LE2 = os.path.abspath(os.path.join(HERE, '..', '..'))
BINARY = {'.xlsx', '.xlsm', '.xls', '.ods', '.zip', '.docx'}
# a problem text that looks like a Prolog exception, not a reason written for a reader
EXCEPTION_LIKE = re.compile(r'existence_error|type_error|instantiation_error|error\(|procedure `|Unknown procedure|domain_error|evaluation_error|permission_error')


def roots():
    lps2 = os.environ.get('LPS2_DIR') or next((d for d in [os.path.join(LE2, '..', 'lps2'), '/lps2'] if os.path.isdir(d)), '')
    plus = os.environ.get('LPS_PLUS_DIR') or next((d for d in [os.path.join(LE2, '..', 'lpsPlus'), '/lpsPlus'] if os.path.isdir(d)), '')
    return {'$LE2': LE2, '$LPS2': os.path.abspath(lps2) if lps2 else '', '$LPSPLUS': os.path.abspath(plus) if plus else ''}


def read_manifest(path):
    rows = []
    for line in open(path, encoding='utf-8'):
        if not line.strip() or line.startswith('#'):
            continue
        cols = line.rstrip('\n').split('\t')
        cols += [''] * (5 - len(cols))
        rows.append(dict(id=cols[0], system=cols[1], server=cols[2], file=cols[3], importer=cols[4]))
    return rows


def resolve(p, rts):
    for k, v in rts.items():
        if p.startswith(k):
            return (v + p[len(k):]) if v else None
    return p if os.path.isabs(p) else os.path.join(LE2, p)


def content_of(path):
    """(name, {'text': ...} | {'base64': ...}) of a file, or of a folder as a zip archive."""
    if os.path.isdir(path):
        buf = io.BytesIO()
        with zipfile.ZipFile(buf, 'w', zipfile.ZIP_DEFLATED) as z:
            for d, _, fs in os.walk(path):
                for f in sorted(fs):
                    full = os.path.join(d, f)
                    z.write(full, os.path.relpath(full, path))
        return os.path.basename(path.rstrip('/')) + '.zip', {'base64': base64.b64encode(buf.getvalue()).decode()}
    name = os.path.basename(path)
    data = open(path, 'rb').read()
    if os.path.splitext(name)[1].lower() in BINARY:
        return name, {'base64': base64.b64encode(data).decode()}
    try:
        return name, {'text': data.decode('utf-8')}
    except UnicodeDecodeError:
        return name, {'base64': base64.b64encode(data).decode()}


def post(url, payload, timeout=900):
    req = urllib.request.Request(url, data=json.dumps(payload).encode(), headers={'Content-Type': 'application/json'})
    t0 = time.time()
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            body = r.read().decode('utf-8', 'replace')
        try:
            return json.loads(body), time.time() - t0
        except ValueError:
            return {'error': 'not JSON: ' + body[:300]}, time.time() - t0
    except Exception as e:            # an HTTP 500, a timeout, a refused connection
        detail = ''
        if hasattr(e, 'read'):
            try:
                detail = e.read().decode('utf-8', 'replace')[:300]
            except Exception:
                pass
        return {'error': f'{type(e).__name__}: {e} {detail}'.strip()}, time.time() - t0


class Server:
    def __init__(self, kind, url):
        self.kind, self.url = kind, url.rstrip('/')

    def op(self, payload, timeout=900):
        if self.kind == 'le2':
            payload = dict(payload, token='myToken123')   # the editor's fixed token (classic_web_api.pl, validate_token/1)
        return post(self.url + ('/leapi' if self.kind == 'le2' else '/lpsapi'), payload, timeout)

    def import_file(self, name, content, importer):
        if self.kind == 'le2':
            p = dict(operation='importForeign', name=name, **content)
            if importer:
                p['importer'] = importer
            r, t = self.op(p)
            if 'document' in r:
                doc = r['document']
                # the fallback (le_import.pl, fallback/7): no translator read the file, its text came back as a comment
                code = [l for l in doc.splitlines() if l.strip() and not l.lstrip().startswith('%')]
                if len(code) <= 2:
                    return dict(ok=False, error='no translator read it: ' + '; '.join(map(str, r.get('notes', []))), t=t)
                return dict(ok=True, doc=doc, name=r.get('source') or r.get('fileName', name), notes=r.get('notes', []), t=t)
            return dict(ok=False, error=r.get('error', r), t=t)
        f = dict(name=name)
        f.update({'source': content['text']} if 'text' in content else content)
        r, t = self.op(dict(operation='convert', files=[f]))
        progs = r.get('programs') or []
        if r.get('ok') and progs and progs[0].get('ok'):
            p = progs[0]
            errs = [d for d in p.get('diagnostics', []) if d.get('severity') == 'error']
            return dict(ok=not errs, doc=p['source'], name=p['name'], notes=[d.get('message') for d in p.get('diagnostics', [])],
                        error='; '.join(d.get('message', '') for d in errs), t=t)
        return dict(ok=False, error=(progs[0].get('error') if progs else r.get('error', r)), t=t)

    def load_check(self, doc, name):
        """(ok, summary): the program loads; for LE2 its own tests run too."""
        if self.kind == 'le2':
            r, _ = self.op(dict(operation='testReport', le=doc, source=name))
            if 'error' in r:
                return False, r['error']
            return True, f"tests {r.get('passed', 0)} passed, {r.get('failed', 0)} failed, {r.get('errors', 0)} errors"
        if name.endswith('.lps'):          # LPS2's own syntax (a Drools rule base opens as one)
            r, _ = self.op(dict(operation='compile', source=doc, name=name))
            if not r.get('ok'):
                errs = [str(d.get('message', d)) for d in r.get('diagnostics', []) if d.get('severity') == 'error']
                return False, ('; '.join(errs) or str(r.get('error', 'did not compile')))[:400]
            return True, 'compiles (LPS)'
        r, _ = self.op(dict(operation='le_compile', source=doc, name=name))
        if not r.get('ok'):
            issues = [str(d.get('message', d)) for d in r.get('issues', []) if d.get('severity', 'error') == 'error']
            return False, ('; '.join(issues) or str(r.get('error', 'did not compile')))[:400]
        return True, 'compiles to LPS'

    def formats(self, doc, name):
        if self.kind == 'le2':
            r, _ = self.op(dict(operation='exportFormats', le=doc, source=name))
        else:
            r, _ = self.op(dict(operation='export_formats', source=doc, name=name))
        return [f['id'] for f in r.get('formats', [])]

    def export(self, doc, name, exporter, partial=False):
        if self.kind == 'le2':
            p = dict(operation='exportForeign', le=doc, source=name, exporter=exporter)
        else:
            p = dict(operation='export', source=doc, name=name, exporter=exporter)
        if partial:
            p['partial'] = True
        r, t = self.op(p)
        r['_t'] = t
        return r


def exported_text(r):
    for k in ('document', 'solidity', 'text'):
        if isinstance(r.get(k), str):
            return r[k]
    return None


def classify(r):
    """OK, REFUSED, SUSPECT (a refusal whose reason reads like a crash) or FAIL."""
    if exported_text(r) is not None and r.get('ok', True) is not False:
        return 'OK', ''
    probs = r.get('problems') or []
    if probs:
        texts = [p.get('message') or p.get('text') or json.dumps(p) for p in probs]
        bad = [t for t in texts if EXCEPTION_LIKE.search(t)]
        if bad:
            return 'SUSPECT', bad[0][:200]
        return 'REFUSED', f"{len(probs)} problem(s): {texts[0][:160]}"
    return 'FAIL', str(r.get('error', r))[:300]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--le2', default=os.environ.get('LE2_URL', 'http://localhost:3050'))
    ap.add_argument('--lps2', default=os.environ.get('LPS2_URL', 'http://localhost:3060'))
    ap.add_argument('--manifest', default=os.path.join(HERE, 'manifest.tsv'))
    ap.add_argument('--only', default='')
    ap.add_argument('--no-back', action='store_true', help='do not open the exported files again')
    ap.add_argument('--json', default='', help='write every result to this file')
    a = ap.parse_args()
    servers = {'le2': Server('le2', a.le2), 'lps2': Server('lps2', a.lps2)}
    rts = roots()
    only = set(x for x in a.only.split(',') if x)
    results, failures = [], 0
    le2_import_ids = {f['id'] for f in servers['le2'].op(dict(operation='importFormats'))[0].get('formats', [])}
    for row in read_manifest(a.manifest):
        if only and row['id'] not in only:
            continue
        res = dict(row)
        results.append(res)
        path = resolve(row['file'], rts)
        if not path or not os.path.exists(path):
            res['status'] = 'SKIP'
            res['why'] = f"{row['file']} is not here"
            print(f"[{row['id']}] SKIP: {res['why']}", flush=True)
            continue
        srv = servers[row['server']]
        name, content = content_of(path)
        imp = srv.import_file(name, content, row['importer'])
        res['import'] = {k: v for k, v in imp.items() if k != 'doc'}
        if not imp['ok']:
            res['status'] = 'FAIL'
            failures += 1
            print(f"[{row['id']}] IMPORT FAIL ({imp['t']:.1f}s): {str(imp.get('error'))[:300]}", flush=True)
            continue
        doc, pname = imp['doc'], imp['name']
        loaded, summary = srv.load_check(doc, pname)
        res['load'] = dict(ok=loaded, summary=summary)
        print(f"[{row['id']}] imported as {pname} ({len(doc.splitlines())} lines, {imp['t']:.1f}s); load: {'ok' if loaded else 'FAIL'}, {summary}", flush=True)
        if not loaded:
            failures += 1
        fmts = srv.formats(doc, pname)
        res['formats'] = fmts
        print(f"    export formats offered: {', '.join(fmts) or '(none)'}", flush=True)
        res['exports'] = {}
        for ex in fmts:
            r = srv.export(doc, pname, ex)
            st, why = classify(r)
            e = dict(status=st, why=why, t=round(r['_t'], 1))
            if st == 'REFUSED':                       # "Write anyway, with residues"
                rp = srv.export(doc, pname, ex, partial=True)
                pst, pwhy = classify(rp)
                if pst == 'OK':
                    e['partial'] = 'OK'
                elif rp.get('partial_impossible'):
                    e['partial'] = 'impossible'
                else:
                    e['partial'] = f"{pst}: {pwhy[:200]}"
                    if pst in ('FAIL', 'SUSPECT'):
                        failures += 1
            if st == 'OK' and not a.no_back:          # the way back: the exported file opened again
                text = exported_text(r)
                fname = r.get('fileName') or f"export.{ex}"
                if ex == 'solidity' and not fname.endswith('.sol'):
                    fname = (r.get('contract') or 'Contract') + '.sol'
                imp_id = ex if ex in le2_import_ids else ''
                back = servers['le2'].import_file(os.path.basename(fname), {'text': text}, imp_id)
                e['back'] = 'OK' if back['ok'] else f"FAIL: {str(back.get('error'))[:200]}"
                if not back['ok']:
                    failures += 1
            if st in ('FAIL', 'SUSPECT'):
                failures += 1
            res['exports'][ex] = e
            extra = ''.join(f"; {k} {e[k]}" for k in ('partial', 'back') if k in e)
            print(f"    {ex:12} {st}{(' — ' + why) if why else ''} ({e['t']}s){extra}", flush=True)
        res['status'] = 'OK' if loaded else 'FAIL'
    if a.json:
        with open(a.json, 'w', encoding='utf-8') as f:
            json.dump(results, f, indent=1, ensure_ascii=False)
    print(f"\n{len(results)} rows, {failures} failure(s)")
    sys.exit(1 if failures else 0)


if __name__ == '__main__':
    main()
