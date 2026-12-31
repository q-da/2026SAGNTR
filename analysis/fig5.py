"""Alternative EPS plot of the archived MNIST scalability observations."""
from pathlib import Path
import csv

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

root = Path(__file__).resolve().parents[1]
with (root/"results/scaling.csv").open() as f:
    rows = list(csv.DictReader(f))
sizes = sorted({int(float(r["n"])) for r in rows})
assert len(sizes) == 7 and len(rows) == 21
fig, axes = plt.subplots(1, 2, figsize=(8, 3.2), layout="constrained")
for ax, fields, ylabel in [
    (axes[0], {"total_s":"Total", "graph_s":"Graph", "factor_s":"Factorization"}, "Time (s)"),
    (axes[1], {"sampled_peak_GiB":"MATLAB process"}, "Sampled peak working set (GiB)")
]:
    for key, name in fields.items():
        v = [[float(r[key]) for r in rows if float(r["n"]) == n] for n in sizes]
        assert all(len(a) == 3 for a in v)
        ax.plot(sizes, np.mean(v,axis=1), marker="o", label=name)
    ax.set(xlabel="Number of images", ylabel=ylabel)
    ax.legend(frameon=False)
axes[0].set_yscale("log")
(root/"output").mkdir(exist_ok=True)
fig.savefig(root/"output/scale18.eps", format="eps")
