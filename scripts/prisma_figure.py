"""Flow diagram of the audit (PRISMA 2020 style) from results/meta/audit_flow.csv -> results/meta/prisma_flow.png"""
import os, sys, pandas as pd, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
M = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results", "meta", ""); out = sys.argv[1] if len(sys.argv) > 1 else M + "prisma_flow.png"
F = pd.read_csv(M + "audit_flow.csv").set_index("step"); x, L = F.excluded, F.left
P = pd.read_csv(M + "focal_effects.csv"); P = P[P.primary]; nex = P.groupby(["paper", "experiment"]).ngroups
rows = [("Identification", "Articles in the Journal of Cognition,\n2018 to September 2026 (n = 472)", f"1. No report of new experiments (n = {x['1']})\nreview, tutorial, commentary, database or similar"),
 ("", f"n = {L['1']}", f"2. No categorical variable (n = {x['2']})"),
 ("", f"n = {L['2']}", f"3. One observation per participant (n = {x['3']})"),
 ("", f"n = {L['3']}", f"4. No link to shared data (n = {x['4']})"),
 ("Data", f"Articles with a link to data (n = {L['4']})", f"5. No open access to the data (n = {x['5a'] + x['5b']})\nnot accessible {x['5a']}; request form or licence {x['5b']}"),
 ("", f"n = {L['5b']}", f"6. No data per trial (n = {x['6']})"),
 ("", f"n = {L['6']}", f"7. Data files not usable (n = {x['7']})"),
 ("", f"n = {L['7']}", f"8. Data already used for another article (n = {x['8']})"),
 ("", f"n = {L['8']}", f"9. No focal effect that can be analysed (n = {x['9a'] + x['9b']})\ncontinuous variable {x['9a']}; not testable on single trials {x['9b']}"),
 ("Included", f"Articles included (n = {L['9b']})", "Waiting: data server not reachable (n = 1)"),
 ("", f"Articles analysed (n = {P.paper.nunique()})\n{nex} experiments, {P.id.nunique()} analyses,\n{len(P):,} focal effects ({(P.type == 'main').sum()} main effects,\n{(P.type == 'interaction').sum()} interactions)", None)]
plt.rcParams.update({"font.size": 9}); fig, ax = plt.subplots(figsize=(6.6, 8.2)); ax.set_xlim(0, 100); ax.axis("off")
gap = 6.6; ys = []; y = 0
for i, r in enumerate(rows): ys.append(y); y -= gap * (1.35 if i == 0 else 1.95 if i == len(rows) - 2 else 1)
ax.set_ylim(ys[-1] - 6, 4)
B = dict(boxstyle="round,pad=0.45,rounding_size=0.25", lw=.9)
prev = None
for i_, ((st, l, r), y) in enumerate(zip(rows, ys)):
    if l:
        t = ax.text(29, y, l, ha="center", va="center", bbox=dict(B, fc="#E8F0F9" if len(l) > 9 else "white", ec="#2B6CB0")); 
    if r:
        w = st == "Included"; ax.text(56, y - (gap * .8 if i_ == 0 else gap / 2 if not w else gap * .72), r, ha="left", va="center", fontsize=8.5, bbox=dict(B, fc="#F7F7F7", ec="#8A8A8A", ls="--" if w else "-"))
fig.canvas.draw(); inv = ax.transData.inverted(); box = {}
for t in ax.texts:
    b = t.get_bbox_patch().get_window_extent().transformed(inv); box[t] = b
left = sorted([b for t, b in box.items() if t.get_ha() == "center"], key=lambda b: -b.y0); right = [b for t, b in box.items() if t.get_ha() == "left"]
for a, b in zip(left, left[1:]): ax.annotate("", (29, b.y1), (29, a.y0), arrowprops=dict(arrowstyle="-|>", color="#444444", lw=.9, shrinkA=0, shrinkB=0, mutation_scale=9))
for b in right: ym = (b.y0 + b.y1) / 2; ax.annotate("", (b.x0, ym), (29, ym), arrowprops=dict(arrowstyle="-|>", color="#8A8A8A", lw=.9, shrinkA=0, shrinkB=0, mutation_scale=9))
fig.savefig(out, dpi=400, bbox_inches="tight", pad_inches=.05)
