// The migration smoke test in a browser: each row of manifest.tsv opened with
// File > Open in the editor of its server, its tests run (LE2) or its problems
// read (LPS2), every format of File > Export (Misc > Export on LPS2) tried,
// "Write anyway, with residues" pressed on a refusal, and each file written
// saved and opened again in LE2's editor. It drives the pages as a person
// would, so it checks what smoke.py cannot: the menus, the dialogs, the
// sign-in and the deployment (the server image) behind them.
//
//   PLAYWRIGHT_BROWSERS_PATH=0 node testing/migration_smoke/live.mjs \
//       [--le2 URL] [--lps2 URL] [--only id,id] [--out DIR] [--headed]
//
// Defaults: the public servers. Sign-in: LIVE_EMAIL and LIVE_PASSWORD, else
// the account of the editor's own e2e tests (editor/tests/import-foreign.spec.ts).
// Read testing/migration_smoke/README.md first.
import { createRequire } from 'module';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { execFileSync } from 'child_process';
import { fileURLToPath } from 'url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const LE2_DIR = path.resolve(HERE, '..', '..');
const require = createRequire(path.join(LE2_DIR, 'editor', 'package.json'));
const { chromium } = require('playwright');

const arg = (name, dflt) => {
    const i = process.argv.indexOf(name);
    return i > 0 ? process.argv[i + 1] : dflt;
};
const LE2 = (arg('--le2', process.env.LE2_URL || 'https://le2.logicalcontracts.com')).replace(/\/$/, '');
const LPS2 = (arg('--lps2', process.env.LPS2_URL || 'https://lps2.logicalcontracts.com')).replace(/\/$/, '');
const ONLY = new Set((arg('--only', '') || '').split(',').filter(Boolean));
const OUT = arg('--out', fs.mkdtempSync(path.join(os.tmpdir(), 'live-smoke-')));
const HEADED = process.argv.includes('--headed');
const EMAIL = process.env.LIVE_EMAIL || 'support@logicalcontracts.com';
const PASSWORD = process.env.LIVE_PASSWORD || 'LE2rocks';
const LONG = 15 * 60 * 1000;                    // a translator or an exporter on a busy server
const EXCEPTION_LIKE = /existence_error|type_error|instantiation_error|error\(|procedure `|Unknown procedure|domain_error|evaluation_error|permission_error/;

fs.mkdirSync(OUT, { recursive: true });

// ---- the manifest, as smoke.py reads it --------------------------------------
function roots() {
    const first = (ds) => ds.find((d) => d && fs.existsSync(d)) || '';
    return {
        $LE2: LE2_DIR,
        $LPS2: first([process.env.LPS2_DIR, path.join(LE2_DIR, '..', 'lps2'), '/lps2']),
        $LPSPLUS: first([process.env.LPS_PLUS_DIR, path.join(LE2_DIR, '..', 'lpsPlus'), '/lpsPlus']),
    };
}
function readManifest() {
    return fs.readFileSync(path.join(HERE, 'manifest.tsv'), 'utf8').split('\n')
        .filter((l) => l.trim() && !l.startsWith('#'))
        .map((l) => { const c = l.split('\t'); return { id: c[0], system: c[1], server: c[2], file: c[3], importer: c[4] || '' }; });
}
function resolve(p, rts) {
    for (const [k, v] of Object.entries(rts)) if (p.startsWith(k)) return v ? v + p.slice(k.length) : null;
    return path.isAbsolute(p) ? p : path.join(LE2_DIR, p);
}
// A folder is picked as a zip archive of its contents, as a person would send it.
function pickable(p) {
    if (!fs.statSync(p).isDirectory()) return p;
    const zip = path.join(OUT, path.basename(p.replace(/\/$/, '')) + '.zip');
    execFileSync('python3', ['-I', '-c',
        'import os,sys,zipfile\nsrc,dst=sys.argv[1],sys.argv[2]\n'
        + 'with zipfile.ZipFile(dst,"w",zipfile.ZIP_DEFLATED) as z:\n'
        + '  for d,_,fs in os.walk(src):\n'
        + '    for f in sorted(fs): full=os.path.join(d,f); z.write(full,os.path.relpath(full,src))\n', p, zip]);
    return zip;
}
const isFallback = (doc) => doc.split('\n').filter((l) => l.trim() && !l.trimStart().startsWith('%')).length <= 2;
// A second refusal that says why no partial export is possible (le_import.pl's
// partial_impossible): leaving out the parts named left a program the target
// cannot be written from at all, which could only be found by trying.
const onTrying = (e) => {
    if (/^REFUSED AGAIN/.test(e.partial || '') && /partial export is not (possible|available)/i.test(e.partialText || '')) {
        e.partial = 'impossible, found on trying: ' + e.partial.replace(/^REFUSED AGAIN after Write anyway: /, '');
        return true;
    }
    return false;
};
const short = (s, n = 200) => String(s ?? '').replace(/\s+/g, ' ').trim().slice(0, n);

// ---- a page and what it says ---------------------------------------------------
// Every alert() a page shows is kept, and dismissed: an alert is how both
// editors say that something could not be done.
function watch(page) {
    page.alerts = [];
    page.on('dialog', async (d) => { page.alerts.push(d.message()); await d.dismiss().catch(() => {}); });
    page.errors = [];
    page.on('pageerror', (e) => page.errors.push(String(e.message || e)));
    return page;
}
async function shot(page, name) {
    const f = path.join(OUT, name.replace(/[^\w.-]+/g, '_') + '.png');
    await page.screenshot({ path: f }).catch(() => {});
    return f;
}
// Wait until one of the predicates (run in the page) gives a non-empty answer, or an alert comes.
async function until(page, fn, arg, timeout = LONG) {
    const t0 = Date.now(), seen = page.alerts.length;
    while (Date.now() - t0 < timeout) {
        if (page.alerts.length > seen) return { alert: page.alerts[page.alerts.length - 1] };
        const v = await page.evaluate(fn, arg).catch(() => null);
        if (v) return v;
        await page.waitForTimeout(500);
    }
    return { timeout: true };
}

// ---- LE2's editor -------------------------------------------------------------
async function le2Page(ctx) {
    const page = watch(await ctx.newPage());
    await page.goto(LE2 + '/editor/index.html');
    await page.waitForSelector('.monaco-editor', { timeout: 120000 });
    await page.evaluate(() => { delete window.showOpenFilePicker; });
    return page;
}
const le2Text = (page) => page.evaluate(() => window.monaco.editor.getEditors()[0].getModel().getValue());

async function le2Open(page, file) {
    const before = await le2Text(page);
    const [chooser] = await Promise.all([
        page.waitForEvent('filechooser'),
        page.evaluate(() => document.getElementById('menu-open').click()),
    ]);
    await chooser.setFiles(file);
    const t0 = Date.now();
    const r = await until(page, (b) => {
        const rep = document.getElementById('import-report');
        const text = window.monaco.editor.getEditors()[0].getModel().getValue();
        return rep && text !== b ? { report: rep.textContent } : null;
    }, before);
    const secs = (Date.now() - t0) / 1000;
    if (r.alert || r.timeout) return { ok: false, error: r.alert || 'no answer in time', secs };
    const doc = await le2Text(page);
    const name = await page.locator('#filename-display').textContent();
    await page.evaluate(() => document.getElementById('import-report')?.remove());
    if (isFallback(doc)) return { ok: false, error: 'no translator read it: ' + short(r.report, 300), secs };
    return { ok: true, doc, name, report: r.report, secs };
}

async function le2Tests(page) {
    await page.evaluate(() => document.getElementById('menu-test-report').click());
    const r = await until(page, () => {
        const rep = document.getElementById('test-report');
        if (!rep) return null;
        const s = rep.querySelector('span');
        return s && !/Running the tests/.test(s.textContent) ? { summary: s.textContent } : null;
    }, null, LONG);
    await page.evaluate(() => document.getElementById('test-report')?.remove());
    if (r.alert || r.timeout) return { ok: false, summary: r.alert || 'no test report in time' };
    const m = /(\d+) passed, (\d+) failed(?:, (\d+) errors)?/.exec(r.summary);
    return { ok: !m || (m[2] === '0' && !m[3]) || /no tests|has no/i.test(r.summary), summary: short(r.summary) };
}

const LE2_EXPORT_DONE = () => {
    for (const id of ['export-result', 'export-refused', 'export-list']) {
        const e = document.getElementById(id);
        if (e) return { id, text: e.innerText };
    }
    return null;
};
async function le2ExportMenu(page) {
    await page.evaluate(() => ['export-result', 'export-refused', 'export-list'].forEach((i) => document.getElementById(i)?.remove()));
    await page.evaluate(() => document.getElementById('menu-export').click());
    return until(page, LE2_EXPORT_DONE, null, 180000);
}
async function le2Formats(page) {
    const r = await le2ExportMenu(page);
    if (r.alert || r.timeout) return { formats: [], why: r.alert || 'no export menu in time' };
    if (r.id === 'export-list') {
        const titles = await page.locator('#export-list div[style*="cursor: pointer"]').allTextContents();
        await page.evaluate(() => document.getElementById('export-list')?.remove());
        return { formats: titles };
    }
    return { formats: ['(the only one)'], direct: r };
}
// One format: the outcome the reader sees, then "Write anyway" on a refusal.
async function le2Export(page, title, i) {
    let r;
    const t0 = Date.now();
    if (title === '(the only one)') {
        r = await le2ExportMenu(page);
    } else {
        const m = await le2ExportMenu(page);
        if (m.id !== 'export-list') return { status: 'FAIL', why: 'the export menu changed: ' + short(m.alert || m.id) };
        await page.locator('#export-list div[style*="cursor: pointer"]').nth(i).click();
        r = await until(page, () => {
            for (const id of ['export-result', 'export-refused']) { const e = document.getElementById(id); if (e) return { id, text: e.innerText }; }
            return null;
        });
    }
    const e = { t: Math.round((Date.now() - t0) / 100) / 10 };
    if (r.alert || r.timeout) return { ...e, status: 'FAIL', why: short(r.alert || 'no answer in time', 300) };
    if (r.id === 'export-result') return { ...e, ...(await le2Saved(page)) };
    const problems = await page.locator('#export-problems li').allInnerTexts();
    const bad = problems.find((p) => EXCEPTION_LIKE.test(p));
    Object.assign(e, bad ? { status: 'SUSPECT', why: short(bad) } : { status: 'REFUSED', why: `${problems.length} problem(s): ${short(problems[0], 160)}` });
    const anyway = page.locator('#export-refused button', { hasText: 'Write anyway' });
    if (await anyway.count()) {
        await anyway.click();
        const p = await until(page, () => {
            for (const id of ['export-result', 'export-refused']) { const x = document.getElementById(id); if (x) return { id }; }
            return null;
        });
        if (p.id === 'export-result') { const s = await le2Saved(page); e.partial = s.status === 'OK' ? 'OK' : s.why; }
        else if (p.id === 'export-refused') {
            e.partialText = await page.locator('#export-refused').innerText();
            e.partial = 'REFUSED AGAIN after Write anyway: ' + short(e.partialText, 200);
        }
        else e.partial = 'FAIL: ' + short(p.alert || 'no answer in time');
        if (e.partial !== 'OK' && !onTrying(e)) e.partialFailed = true;
    } else e.partial = 'impossible';
    await page.evaluate(() => document.getElementById('export-refused')?.remove());
    return e;
}
// The written file, saved with Save… as the reader would.
async function le2Saved(page) {
    const text = await page.locator('#export-text').textContent();
    let file = null;
    const save = page.locator('#export-result button', { hasText: 'Save' });
    if (await save.count()) {
        const [dl] = await Promise.all([page.waitForEvent('download', { timeout: 30000 }), save.click()]);
        file = path.join(OUT, 'exports', dl.suggestedFilename());
        await dl.saveAs(file);
    }
    await page.evaluate(() => document.getElementById('export-result')?.remove());
    if (!text || !text.trim()) return { status: 'FAIL', why: 'an empty file was written' };
    return { status: 'OK', file };
}

// ---- LPS2's IDE ------------------------------------------------------------------
async function lps2Page(ctx) {
    const page = watch(await ctx.newPage());
    await page.goto(LPS2 + '/ide');
    await page.waitForFunction(() => window.LPS && window.LPS.state && window.LPS.state.editor, null, { timeout: 120000 });
    await page.evaluate(() => { delete window.showOpenFilePicker; });
    return page;
}
async function lps2Menu(page, menu, item) {
    await page.evaluate(() => document.getElementById('dialog').classList.remove('on'));
    await page.locator('#menubar .menu', { has: page.locator('.menu-title', { hasText: new RegExp(`^${menu}$`) }) }).click();
    const it = page.locator('#menubar .menu.open .dropdown .item', { hasText: item }).first();
    if (await it.evaluate((n) => n.classList.contains('disabled'))) {
        const why = await it.getAttribute('title');
        await page.keyboard.press('Escape');
        await page.mouse.click(5, 5);
        return { disabled: short(why, 300) };
    }
    await it.click();
    return {};
}
const lps2Tab = (page) => page.evaluate(() => ({ name: window.LPS.tabs.activeTab()?.name, text: window.LPS.state.editor.getValue(),
                                                  n: window.LPS.tabs.tabs?.length }));
const lps2Status = (page) => page.evaluate(() => { const s = document.getElementById('status'); return { text: s.textContent, err: s.classList.contains('has-errors') }; });

async function lps2Open(page, file) {
    const before = await lps2Tab(page);
    const [chooser] = await Promise.all([page.waitForEvent('filechooser'), lps2Menu(page, 'File', 'Open…')]);
    await chooser.setFiles(file);
    const t0 = Date.now();
    const r = await until(page, (b) => {
        const s = document.getElementById('status').textContent;
        if (/^converting /.test(s)) return null;
        const name = window.LPS.tabs.activeTab()?.name;
        if (name !== b) return { status: s };
        if (/could not convert|cannot read/.test(s) || document.getElementById('dialog').classList.contains('on')) return { status: s, failed: true };
        return null;
    }, before.name);
    const secs = (Date.now() - t0) / 1000;
    if (r.alert || r.timeout || r.failed) {
        const dlg = await page.locator('#dialog.on').innerText().catch(() => '');
        return { ok: false, error: short(r.alert || r.status || 'no answer in time', 300) + (dlg ? ' | ' + short(dlg, 300) : ''), secs };
    }
    const tab = await lps2Tab(page);
    if (/could not|error/i.test(r.status) && !tab.text) return { ok: false, error: short(r.status, 300), secs };
    return { ok: true, doc: tab.text, name: tab.name, report: r.status, secs };
}
// The IDE checks a program as it opens: its problems are the editor's error markers.
async function lps2Check(page) {
    await page.waitForTimeout(4000);
    const r = await until(page, () => {
        const s = document.getElementById('status').textContent;
        return /checking|compiling|loading|converting/i.test(s) ? null : { s };
    }, null, 180000);
    const errs = await page.evaluate(() => {
        const m = window.LPS.state.editor.getModel();
        return window.LPS.monaco.editor.getModelMarkers({ resource: m.uri }).filter((x) => x.severity === 8).map((x) => `line ${x.startLineNumber}: ${x.message}`);
    });
    return { ok: errs.length === 0, summary: errs.length ? `${errs.length} error(s): ${short(errs[0], 250)}` : `no errors (${short(r.s || '', 80)})` };
}
const LPS2_DIALOG = () => {
    const d = document.getElementById('dialog');
    const s = document.getElementById('status');
    if (d.classList.contains('on')) return { title: document.getElementById('dialog-title').textContent };
    if (/^Export:/.test(s.textContent)) return { status: s.textContent };
    return null;
};
async function lps2Formats(page) {
    const m = await lps2Menu(page, 'Misc', 'Export to another system');
    if (m.disabled) return { formats: [], why: 'menu disabled: ' + m.disabled };
    const r = await until(page, LPS2_DIALOG, null, 180000);
    if (r.alert || r.timeout || r.status) return { formats: [], why: short(r.alert || r.status || 'no export menu in time') };
    if (r.title === 'Export to another system') {
        const titles = await page.locator('#dialog-body li a').allTextContents();
        const none = titles.length ? '' : await page.locator('#dialog-body').innerText();
        await page.evaluate(() => document.getElementById('dialog').classList.remove('on'));
        return titles.length ? { formats: titles } : { formats: [], why: short(none) };
    }
    await page.evaluate(() => document.getElementById('dialog').classList.remove('on'));
    return { formats: ['(the only one)'] };
}
async function lps2Export(page, title, i) {
    const t0 = Date.now();
    await lps2Menu(page, 'Misc', 'Export to another system');
    let r = await until(page, LPS2_DIALOG, null, 180000);
    if (title !== '(the only one)') {
        if (r.title !== 'Export to another system') return { status: 'FAIL', why: 'the export menu changed: ' + short(r.title || r.status || r.alert) };
        await page.locator('#dialog-body li a').nth(i).click();
        await page.waitForFunction(() => !document.getElementById('dialog').classList.contains('on'), null, { timeout: 10000 }).catch(() => {});
        r = await until(page, LPS2_DIALOG);
    }
    const e = { t: Math.round((Date.now() - t0) / 100) / 10 };
    if (r.alert || r.timeout || r.status) return { ...e, status: 'FAIL', why: short(r.alert || r.status || 'no answer in time', 300) };
    if (/^Exported as/.test(r.title)) return { ...e, ...(await lps2Saved(page)) };
    if (!/not translatable/.test(r.title)) {
        const body = await page.locator('#dialog-body').innerText();
        await page.evaluate(() => document.getElementById('dialog').classList.remove('on'));
        return { ...e, status: 'FAIL', why: short(r.title + ': ' + body, 300) };
    }
    const problems = await page.locator('#dialog-body ul.export-problems li').allInnerTexts();
    const bad = problems.find((p) => EXCEPTION_LIKE.test(p));
    Object.assign(e, bad ? { status: 'SUSPECT', why: short(bad) } : { status: 'REFUSED', why: `${problems.length} problem(s): ${short(problems[0], 160)}` });
    const anyway = page.locator('#dialog-actions button', { hasText: 'Write anyway' });
    if (await anyway.count()) {
        await anyway.click();
        await page.waitForFunction(() => !document.getElementById('dialog').classList.contains('on'), null, { timeout: 10000 }).catch(() => {});
        const p = await until(page, LPS2_DIALOG);
        if (p.title && /^Exported as/.test(p.title)) { const s = await lps2Saved(page); e.partial = s.status === 'OK' ? 'OK' : s.why; }
        else if (p.title && /not translatable/.test(p.title)) {
            e.partialText = await page.locator('#dialog-body').innerText();
            e.partial = 'REFUSED AGAIN after Write anyway: ' + short(e.partialText, 200);
        }
        else e.partial = 'FAIL: ' + short(p.alert || p.status || p.title || 'no answer in time');
        if (e.partial !== 'OK' && !onTrying(e)) e.partialFailed = true;
    } else e.partial = 'impossible';
    await page.evaluate(() => document.getElementById('dialog').classList.remove('on'));
    return e;
}
async function lps2Saved(page) {
    const text = await page.locator('#dialog-body pre').first().textContent().catch(() => '');
    let file = null;
    const save = page.locator('#dialog-actions button', { hasText: 'Save' });
    if (await save.count()) {
        const [dl] = await Promise.all([page.waitForEvent('download', { timeout: 30000 }), save.click()]);
        file = path.join(OUT, 'exports', dl.suggestedFilename());
        await dl.saveAs(file);
    }
    await page.evaluate(() => document.getElementById('dialog').classList.remove('on'));
    if (!text || !text.trim()) return { status: 'FAIL', why: 'an empty file was written' };
    return { status: 'OK', file };
}

// ---- the run ------------------------------------------------------------------------
async function main() {
    const browser = await chromium.launch({ headless: !HEADED });
    const ctx = await browser.newContext({ acceptDownloads: true, viewport: { width: 1400, height: 900 } });
    for (const base of [LE2, LPS2]) {
        const r = await ctx.request.post(base + '/login', { form: { email: EMAIL, password: PASSWORD, return: '/' }, maxRedirects: 0 });
        const who = await (await ctx.request.get(base + (base === LPS2 ? '/whoami' : '/whoami'))).text().catch(() => '');
        console.log(`signed in at ${base}: HTTP ${r.status()} ${/"loggedIn" *: *true/.test(who) ? '(signed in)' : '(NOT signed in: ' + short(who, 120) + ')'}`);
    }
    const build = await (await ctx.request.get(LE2 + '/build_info')).text().catch(() => '?');
    const lpsBuild = await (await ctx.request.get(LPS2 + '/BUILD.txt')).text().catch(() => '?');
    console.log(`LE2 ${short(build)} · LPS2 built ${short(lpsBuild)} · output in ${OUT}\n`);
    fs.mkdirSync(path.join(OUT, 'exports'), { recursive: true });
    const rts = roots();
    const results = [];
    let failures = 0;
    const back = await le2Page(ctx);                // the way back: one LE2 editor for every written file
    for (const row of readManifest()) {
        if (ONLY.size && !ONLY.has(row.id)) continue;
        const res = { ...row };
        results.push(res);
        const p = resolve(row.file, rts);
        if (!p || !fs.existsSync(p)) { res.status = 'SKIP'; console.log(`[${row.id}] SKIP: ${row.file} is not here`); continue; }
        const lps = row.server === 'lps2';
        let page;
        try {
            page = lps ? await lps2Page(ctx) : await le2Page(ctx);
            const imp = lps ? await lps2Open(page, pickable(p)) : await le2Open(page, pickable(p));
            res.import = { ...imp, doc: undefined };
            if (!imp.ok) {
                res.status = 'FAIL'; failures++;
                res.shot = await shot(page, `${row.id}-import`);
                console.log(`[${row.id}] IMPORT FAIL (${imp.secs.toFixed(1)}s): ${imp.error}`);
                continue;
            }
            const chk = lps ? await lps2Check(page) : await le2Tests(page);
            res.load = chk;
            if (!chk.ok) failures++;
            console.log(`[${row.id}] opened as ${imp.name} (${imp.doc.split('\n').length} lines, ${imp.secs.toFixed(1)}s); ${lps ? 'check' : 'tests'}: ${chk.ok ? 'ok' : 'FAIL'}, ${chk.summary}`);
            // An LPS program (a Drools rule base): Export needs Logical English, so Convert first, as the menu says.
            if (lps && /\.(lps|pl)$/.test(imp.name)) {
                const c = await lps2Menu(page, 'Misc', 'Convert to Logical English');
                if (c.disabled) console.log(`    convert to LE: menu disabled: ${c.disabled}`);
                else {
                    const r = await until(page, (n) => window.LPS.tabs.activeTab()?.name !== n ? { name: window.LPS.tabs.activeTab().name } : null, imp.name, 300000);
                    await page.evaluate(() => document.getElementById('dialog').classList.remove('on'));
                    console.log(`    convert to LE: ${r.name ? 'opened ' + r.name : 'FAIL ' + short(r.alert || 'no answer in time')}`);
                    if (!r.name) { failures++; res.convert = 'FAIL'; }
                    else res.load.converted = await lps2Check(page);
                }
            }
            const f = lps ? await lps2Formats(page) : await le2Formats(page);
            res.formats = f.formats;
            console.log(`    export formats offered: ${f.formats.join(', ') || '(none)'}${f.why ? ' — ' + f.why : ''}`);
            res.exports = {};
            for (let i = 0; i < f.formats.length; i++) {
                const title = f.formats[i];
                const e = lps ? await lps2Export(page, title, i) : await le2Export(page, title, i);
                if (e.status === 'FAIL' || e.status === 'SUSPECT') { failures++; e.shot = await shot(page, `${row.id}-${title}`); }
                if (e.partialFailed) failures++;
                if (e.status === 'OK' && e.file) {
                    const b = await le2Open(back, e.file);
                    e.back = b.ok ? 'OK' : 'FAIL: ' + short(b.error);
                    if (!b.ok) { failures++; await shot(back, `${row.id}-${title}-back`); }
                }
                res.exports[title] = e;
                const extra = ['partial', 'back'].filter((k) => e[k]).map((k) => `; ${k} ${e[k]}`).join('');
                console.log(`    ${title.padEnd(44)} ${e.status}${e.why ? ' — ' + e.why : ''} (${e.t}s)${extra}`);
            }
            if (page.errors.length) { res.pageErrors = page.errors.slice(0, 5); console.log(`    page errors: ${short(page.errors.join(' | '), 300)}`); }
            res.status = res.load.ok ? 'OK' : 'FAIL';
        } catch (err) {
            res.status = 'FAIL'; failures++;
            res.error = String(err.message || err);
            if (page) res.shot = await shot(page, `${row.id}-crash`);
            console.log(`[${row.id}] DRIVER FAIL: ${short(res.error, 400)}`);
        } finally {
            if (page) await page.close().catch(() => {});
        }
    }
    fs.writeFileSync(path.join(OUT, 'results.json'), JSON.stringify(results, null, 1));
    console.log(`\n${results.length} rows, ${failures} failure(s); results.json and screenshots in ${OUT}`);
    await browser.close();
    process.exit(failures ? 1 : 0);
}
main();
