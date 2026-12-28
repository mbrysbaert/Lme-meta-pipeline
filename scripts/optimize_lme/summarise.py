#!/usr/bin/env python3
"""Collect the json files of run_one.R into models.csv, focal.csv and a short summary.md with only the cases to look at.
Usage: summarise.py <folder with json files> <results/optimize_lme/set>"""
import csv, glob, json, os, re, sys
from collections import Counter
src, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True)
M, F = [], []
for p in sorted(glob.glob(f'{src}/**/*.json', recursive=True)):
    try: j = json.load(open(p))
    except ValueError: j = {'models': [dict(zip(('study', 'arm'), os.path.basename(p)[:-5].split('__')), status='killed while writing')], 'focal': []}
    M += j['models']; F += j['focal']
new = {(m['study'], m['arm']) for m in M}
def merge(name, rows):            # rows of earlier runs stay, unless the analysis was run again
    f = f'{out}/{name}.csv'
    old = [r for r in csv.DictReader(open(f)) if (r['study'], r['arm']) not in new] if os.path.exists(f) else []
    rows = old + rows; cols = list(dict.fromkeys(c for r in rows for c in r))
    clean = lambda v: '' if v is None or v == [] or v == {} else ' '.join(str(v).split())
    rows = [{c: clean(r.get(c)) for c in cols} for r in rows]; rows.sort(key=lambda r: (r['study'], r['arm'], r.get('model', '')))
    with open(f, 'w', newline='') as h: w = csv.DictWriter(h, cols); w.writeheader(); w.writerows(rows)
    return rows
M, F = merge('models', M), merge('focal', F)
# stages of the runs that did not finish, from their console logs (only lines about the fitting; no lines about participants)
STAGE = re.compile(r'^\s*\[\d\d:\d\d:\d\d\]|^(Batch done|Fallback|Fitting the|Pruning|Module \d done|Accuracy LRT|Error)|time limit|Time limit')
unfinished = {(m['study'], m['arm']) for m in M if m['status'].startswith(('killed', 'crash', 'error'))}
U = []
for p in sorted(glob.glob(f'{src}/**/*.log', recursive=True)):
    k = tuple(os.path.basename(p)[:-4].split('__'))
    if k in unfinished:
        z = [l.rstrip()[:220] for l in open(p, errors='replace') if STAGE.search(l) and 'participant(s)' not in l]
        U += [f'## {k[0]} ({k[1]})', '', *('    ' + l for l in z[-40:]), '']
if U: open(f'{out}/unfinished.md', 'w').write('# Last stages of the runs that did not finish\n\n' + '\n'.join(U))
elif os.path.exists(f'{out}/unfinished.md') and not unfinished: os.remove(f'{out}/unfinished.md')
num = lambda x: float(x) if x not in ('', 'NA', None) else None
true = lambda x: str(x).lower() == 'true'
why = {r.split('\t')[0]: r.strip().split('\t')[1] for r in open('scripts/optimize_lme/pilot.tsv')} if out.rstrip('/').endswith('pilot') else {}
L = [f'# Test of optimize_lme: {os.path.basename(out.rstrip("/"))}', '',
     f'{len({m["study"] for m in M})} analyses, {len(M)} models; function: {", ".join(sorted({m.get("function_sha", "") for m in M} - {""}))}. Arms and columns: docs/optimize_lme_test.md.', '']
arms = [('raw', 'gaussian'), ('raw', 'binomial'), ('inverse', 'gaussian'), ('default', 'default family'), ('default', 'binomial')]
L += ['| Arm, model | finished | not singular | singular, harmless (intercept at 0) | singular, slope or correlation | optimum missed (> 0.1) | seconds, median (max) |', '|---|---|---|---|---|---|---|']
for a, m in arms:
    R = [x for x in M if x['arm'] == a and x.get('model') == m and x['status'] == 'ok']
    if not R: continue
    s = sorted(num(x['seconds']) or 0 for x in R)
    L.append(f'| {a}, {m} | {len(R)} | {sum(not true(x["singular"]) for x in R)} | {sum(true(x["singular"]) and x["singular_cause"].startswith("only") for x in R)} | '
             f'{sum(true(x["singular"]) and not x["singular_cause"].startswith("only") for x in R)} | {sum((num(x.get("ll_missed")) or 0) > .1 for x in R)} | {s[len(s)//2]:.0f} ({s[-1]:.0f}) |')
bad = [x for x in M if x['status'] != 'ok']
L += ['', '## Did not finish', '', 'By status: ' + (', '.join(f'{k} {v}' for k, v in Counter(x['status'] for x in bad).items()) or 'none') +
      f'. Refused as "ambiguous" at first, then run with one limit of 50%: {sum(bool(x.get("refused_first")) for x in M)} models.', '']
g = {}
for x in bad: g.setdefault((x['status'], (x.get('message') or '')[:160], (x.get('where') or '')[-90:]), []).append(f'{x["study"]} ({x["arm"]})')
if U: L += ['Last stages of these runs: unfinished.md.', '']
L += [f'- **{k[0]}**: {k[1]}{" [" + k[2] + "]" if k[2] else ""}: {len(v)}: {", ".join(v[:6])}{" ..." if len(v) > 6 else ""}' for k, v in sorted(g.items(), key=lambda z: -len(z[1]))]
att = []
for x in M:
    if x['status'] != 'ok': continue
    r = []
    if true(x['singular']) and not x['singular_cause'].startswith('only'): r.append('still singular (slope or correlation)')
    if (num(x.get('ll_missed')) or 0) > .1: r.append(f'optimum missed by {num(x["ll_missed"]):.2f}')
    if x.get('fallback'): r.append('maximal model failed: ' + x['fallback'][:50])
    gap = (num(x.get('ll_pipeline')) or 0) - (num(x.get('logLik')) or 0) if num(x.get('ll_pipeline')) is not None and true(x.get('same_n')) else 0
    if gap > 3: r.append(f'pipeline model fits better by {gap:.0f} log-likelihood units ({x.get("npar_pipeline")} against {x.get("npar")} parameters)')
    q = num(x.get('se_returned'))
    if q and not 1/1.25 < q < 1.25: r.append(f'returned SE is {q:.2f} x the SE of the check refit')
    if x.get('self_checks') and len(set(x['self_checks'].split(' of '))) > 1: r.append('self-checks ' + x['self_checks'] + ' ' + x.get('failed_checks', '')[:80].replace('|', '/'))
    if not true(x.get('html')) or not true(x.get('technical')): r.append('report missing')
    if x.get('separation'): r.append('conditions with only correct or only wrong answers')
    if x.get('stopped_fits'): r.append('fits stopped or second start: ' + x['stopped_fits'][:120].replace('|', '/'))
    if x.get('same_n') and not true(x['same_n']): r.append('other number of trials')
    if x.get('test_error'): r.append('test: ' + x['test_error'][:60])
    if r: att.append(f'| {x["study"]} | {x["arm"]}, {x["model"]} | {"; ".join(r)} |')
L += ['', f'## Finished, but look at ({len(att)})', '', '| Analysis | Model | What |', '|---|---|---|'] + att[:80] + ([f'... and {len(att)-80} more in models.csv'] if len(att) > 80 else [])
L += ['', '## Focal effects: optimize_lme against the pipeline (same trials, same test)', '',
      '| Arm, model | effects | median SE ratio | by-participant slope: both / only pipeline / only optimize_lme / neither (within effects) | significant: both / only pipeline / only optimize_lme / neither |', '|---|---|---|---|---|']
chg = []
for a, m in arms[:3]:
    R = [x for x in F if x['arm'] == a and x['model'] == m and num(x['p_optimize']) is not None and num(x['p_pipeline']) is not None]
    if not R: continue
    q = sorted(num(x['se_optimize']) / num(x['se_pipeline']) for x in R if num(x['se_optimize']) and num(x['se_pipeline']))
    c = Counter((num(x['p_pipeline']) < .05, num(x['p_optimize']) < .05) for x in R)
    s = Counter((true(x['slope_pipeline']), true(x['slope_optimize'])) for x in R if true(x['within']))
    T, N = True, False
    L.append(f'| {a}, {m} | {len(R)} | {q[len(q)//2]:.3f} | {s[T,T]} / {s[T,N]} / {s[N,T]} / {s[N,N]} | {c[T,T]} / {c[T,N]} / {c[N,T]} / {c[N,N]} |' if q else f'| {a}, {m} | {len(R)} | | | {c[T,T]} / {c[T,N]} / {c[N,T]} / {c[N,N]} |')
    for x in R:
        e, o = num(x['est_optimize']), num(x['est_pipeline'])
        if (num(x['p_pipeline']) < .05) != (num(x['p_optimize']) < .05) or (e and o and e * o < 0 and min(num(x['p_pipeline']), num(x['p_optimize'])) < .05): chg.append(x)
D = [x for x in F if x['arm'] == 'default' and x['model'] == 'default family' and num(x['p_optimize']) is not None and num(x['p_stored']) is not None]
if D: L += ['', f'Default settings (own limits and family) against the stored raw-RT analysis: other conclusion for {sum((num(x["p_optimize"]) < .05) != (num(x["p_stored"]) < .05) for x in D)} of {len(D)} focal effects; '
            f'against the stored -1000/RT analysis: {sum((num(x["p_optimize"]) < .05) != (num(x["p_stored_inverse"]) < .05) for x in D if num(x["p_stored_inverse"]) is not None)} of {sum(num(x["p_stored_inverse"]) is not None for x in D)}.']
f3 = lambda x: '' if num(x) is None else f'{num(x):.3g}'
L += ['', f'## Conclusion changes ({len(chg)})', '', '| Analysis | Arm, model | Effect | estimate, SE, p: pipeline | optimize_lme |', '|---|---|---|---|---|'] + [
    f'| {x["study"]} | {x["arm"]}, {x["model"]} | {x["term"]} | {f3(x["est_pipeline"])}, {f3(x["se_pipeline"])}, {f3(x["p_pipeline"])} | {f3(x["est_optimize"])}, {f3(x["se_optimize"])}, {f3(x["p_optimize"])} |' for x in chg[:60]]
if why: L += ['', '## Why these analyses', '', '; '.join(f'{w}: {", ".join(k for k in why if why[k] == w)}' for w in dict.fromkeys(v for k, v in why.items() if k != 'study'))]
open(f'{out}/summary.md', 'w').write('\n'.join(L) + '\n'); print(f'{len(M)} models, {len(F)} focal rows')
