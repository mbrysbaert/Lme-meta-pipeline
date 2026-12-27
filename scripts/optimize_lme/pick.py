#!/usr/bin/env python3
"""Choose the pilot analyses for the test of optimize_lme (docs/optimize_lme_test.md); the rest is the unseen set.
Writes scripts/optimize_lme/pilot.tsv (study, reason) and unseen.txt. Fixed rules, no random choice."""
import csv, json, os, yaml
from collections import defaultdict
here = os.path.dirname(os.path.abspath(__file__))
S = {}
for i in sorted(os.listdir('studies')):
    p = f'studies/{i}/run_info.json'
    if not os.path.exists(p): continue
    j, s = json.load(open(p)), yaml.safe_load(open(f'studies/{i}/spec.yaml'))
    if j.get('status') == 'ok' and not s['data'].get('manual'): S[i] = (j, s)   # joc.344: no data on GitHub
N = {r['study']: int(r['n_obs']) for r in csv.DictReader(open('results/varcomp.csv')) if r['analysis'] == 'gaussian'}
acc = defaultdict(lambda: [0, 0.0])
for r in csv.DictReader(open('results/audit_cells.csv')):
    if r['dv_type'] == 'accuracy' and r['dv'] not in ('', 'NA'):
        acc[r['id']][0] += int(r['n']); acc[r['id']][1] += int(r['n']) * float(r['dv'])
mean_acc = {k: b / a for k, (a, b) in acc.items() if a}
paper = lambda i: i.split('_')[0]
pick, used = [], set()
def add(cands, k, why, new_paper=True):
    n = 0
    for i in cands:
        if n == k: return
        if i in S and i not in used and not (new_paper and paper(i) in {paper(u) for u in used}):
            used.add(i); pick.append((i, why)); n += 1
bad = [i for i in S if any(v.get('converged') is False and 're' in (v.get('note') or 'structure') for v in S[i][0]['models'].values())
       and S[i][1]['dv_type'] != 'ordinal' or
       any(m == 'gaussian' and v.get('converged') is False for m, v in S[i][0]['models'].items())]
# one problem analysis per paper x type of DV: near-copies (other experiments of the same paper) stay in the unseen set
seen = set()
for i in bad:
    k = (paper(i), S[i][1]['dv_type'])
    if k not in seen: seen.add(k); add([i], 1, 'pipeline never converged', new_paper=False)
size = sorted((i for i in N if i in S), key=N.get)
add(['joc73_e1_expect', 'joc393_e1'], 2, 'empty cells')
add([i for i in S if S[i][1].get('covariates')], 1, 'covariate')
add(sorted(S, key=lambda i: -max(len(f.get('levels') or []) for f in S[i][1]['factors'])), 2, 'factor with many levels')
add([i for i in S if len(S[i][1]['factors']) == 4 and S[i][1]['dv_type'] == 'rt'], 1, 'four factors')
add(size[::-1], 2, 'very large')
add([i for i in size[::-1] if S[i][1]['dv_type'] == 'rt'], 1, 'very large, RT')
add(size, 2, 'very small')
add(sorted((i for i in mean_acc if i in S), key=lambda i: -mean_acc[i]), 2, 'accuracy near ceiling')
add([i for i in S if S[i][0].get('slopes_unidentified') and S[i][1]['dv_type'] == 'accuracy'], 1, 'slopes without replication')
easy = [i for i in S if all(v.get('converged') and v.get('fallback_step') == 1 for v in S[i][0]['models'].values()) and 2000 < N.get(i, 0) < 10000]
for t in ('rt', 'accuracy', 'continuous'): add([i for i in easy if S[i][1]['dv_type'] == t], 1, 'easy')
with open(f'{here}/pilot.tsv', 'w') as f:
    f.write('study\treason\n'); f.writelines(f'{i}\t{w}\n' for i, w in pick)
rest = [i for i in S if i not in used]
open(f'{here}/unseen.txt', 'w').write('\n'.join(rest) + '\n')
print(len(S), 'analyses;', len(pick), 'pilot;', len(rest), 'unseen;', len(bad), 'with a problem model')
