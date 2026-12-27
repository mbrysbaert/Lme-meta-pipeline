#!/usr/bin/env python3
"""GITHUB_OUTPUT lines: the analyses of a set (pilot / unseen) divided over jobs of about equal weight.
Analyses already in results/optimize_lme/<set>/models.csv with this version of the function are left out."""
import csv, hashlib, json, os, re, sys
which, only = sys.argv[1], sys.argv[2].split() if len(sys.argv) > 2 else []
assert which in ('pilot', 'unseen') and all(re.fullmatch(r'[A-Za-z0-9_]+', x) for x in only)
d = 'scripts/optimize_lme/'
todo = [l.split('\t')[0].strip() for l in open(d + ('pilot.tsv' if which == 'pilot' else 'unseen.txt'))]
todo = [x for x in todo if x and x != 'study']
if only: todo = [x for x in todo if x in only]
sha = hashlib.sha256(open('R/dev/optimize_lme.R', 'rb').read()).hexdigest()[:12]
done, f = set(), f'results/optimize_lme/{which}/models.csv'
if os.path.exists(f) and not only:
    bad = {r['study'] for r in csv.DictReader(open(f)) if r['status'] == 'not started'}
    done = {r['study'] for r in csv.DictReader(open(f)) if r['function_sha'] == sha} - bad
todo = [x for x in todo if x not in done]
N = {r['study']: int(r['n_obs']) for r in csv.DictReader(open('results/varcomp.csv')) if r['analysis'] == 'gaussian'}
k = min(len(todo), 32 if which == 'pilot' else 48)
load, sh = [0] * k, [[] for _ in range(k)]
for x in sorted(todo, key=lambda x: -N.get(x, 5000)):
    j = load.index(min(load)); sh[j].append(x); load[j] += N.get(x, 5000) + 3000
print('shards=' + json.dumps([' '.join(s) for s in sh])); print('any=' + ('true' if todo else 'false'))
open(os.environ.get('LIST', '/dev/null'), 'w').write('\n'.join('studies/' + x for x in todo) + '\n')
