"""Recompute paired ACC tests, model sizes and rank tests from archived runs."""
import csv
from pathlib import Path

import numpy as np
from scipy import stats

ROOT = Path(__file__).resolve().parents[1]
SEEDS = [11, 101, 202, 303, 404, 505, 606, 707, 808, 909]


def read(name):
    with (ROOT / 'results' / (name + '.csv')).open(encoding='utf-8-sig') as f:
        return list(csv.DictReader(f))


def close(actual, expected):
    np.testing.assert_allclose(actual, np.asarray(expected, float), atol=1e-8, rtol=1e-8)


def paired(rows, table, group, size):
    assert len(rows) == size
    raw = []
    for r in rows:
        key = group(r)
        method = r.get('method', 'SAGNMF')
        a, b = table[key, 'SAGNTR'], table[key, method]
        assert len(a) == 10 and a.keys() == b.keys()
        diff = np.array([a[i] - b[i] for i in sorted(a)])
        se = diff.std(ddof=1) / np.sqrt(len(diff))
        margin = stats.t.ppf(.975, 9) * se
        p = 1 if np.all(diff == 0) else stats.ttest_1samp(diff, 0).pvalue
        close([diff.mean(), diff.mean()-margin, diff.mean()+margin, p],
              [r[k] for k in ('delta', 'lo', 'hi', 'p')])
        raw.append(p)
    order = np.argsort(raw)
    holm = np.maximum.accumulate(np.array(raw)[order] * np.arange(size, 0, -1))
    close(np.minimum(holm, 1), [rows[i]['holm'] for i in order])
    print(f'{size} contrasts verified, {sum(holm < .05)} significant after Holm adjustment.')


def index(rows, group):
    table = {}
    for row in rows:
        splits = table.setdefault((group(row), row['method']), {})
        seed = int(float(row['seed']))
        assert seed not in splits
        splits[seed] = float(row['ACC'])
    return table


def main():
    runs = read('runs')
    data = index(runs, lambda r: r['dataset'])
    budgets = index(read('supervision'), lambda r: (r['dataset'], int(float(r['m']))))
    paired(read('primary'), data, lambda r: r['dataset'], 10)
    paired(read('ablation'), data, lambda r: r['dataset'], 54)
    paired(read('supervision_tests'), budgets, lambda r: (r['dataset'], int(r['m'])), 48)
    cfg = {r['dataset']: r for r in read('../settings')}
    assert len(cfg) == 10
    reductions = []
    for row in read('matrix'):
        name = row['Dataset']
        d = cfg[name]
        a, b, z = [int(d[k]) for k in ('r1', 'r2', 'r3')]
        side = {'JAFFE': 64, 'MNIST': 28, 'Fashion-MNIST': 28}.get(name, 32)
        c = a*z
        assert c*3 == int(d['labeled'])
        shared = (int(d['evaluated'])+c)*c
        tr = b*side*(a+z)+shared
        mf = side**2*c+shared
        reductions.append(100*(1-tr/mf))
        close([tr, mf, reductions[-1]], [row['Total_SAGNTR'], row['Total_SAGNMF'], row['Reduction_pct']])
        ids = np.loadtxt(ROOT/'protocol'/f'{name}_source.csv', dtype=int, ndmin=1)
        assert len(set(ids)) == len(ids) == int(d['evaluated'])+3*c
        for seed in SEEDS:
            split = np.loadtxt(ROOT/'protocol'/f'{name}_{seed}_split.csv', delimiter=',', dtype=int)
            np.testing.assert_array_equal(np.sort(split[:, 0]), np.arange(1, len(ids)+1))
            np.testing.assert_array_equal(split[:3*c, 1], np.repeat(np.arange(1,c+1), 3))
    assert len(reductions) == 10
    print(f'Mean parameter reduction {np.mean(reductions):.2f}%')
    for ref in read('friedman'):
        k = int(ref['k'])
        methods = ['SAGNTR','GNTD','GDNTD','NTD','NTR','GLTD','NTF','GNTR'][:k]
        means = []
        for d in cfg:
            splits = [data[d, m] for m in methods]
            common = sorted(set(SEEDS).intersection(*splits))
            assert len(common) == (4 if k == 8 and d in ('Fashion-MNIST','CIFAR10-gray') else 10)
            means.append([np.mean([s[i] for i in common]) for s in splits])
        f = stats.friedmanchisquare(*np.array(means).T)
        ranks = stats.rankdata(-np.array(means), axis=1).mean(axis=0)
        cd = stats.studentized_range.ppf(.95,k,np.inf)*np.sqrt(k*(k+1)/(12*len(cfg)))
        close([f.statistic, f.pvalue, cd], [ref['statistic'],ref['p'],ref['cd']])
        print(f'Friedman({k-1}) = {f.statistic:.2f}, Nemenyi CD = {cd:.3f}')
        print(dict(zip(methods, ranks.tolist())))
    target = ROOT/'output'
    target.mkdir(exist_ok=True)
    with (target/'summary.csv').open('w',newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['dataset','method','n','metric','mean','sample_sd'])
        for d,m in data:
            subset = [r for r in runs if r['dataset']==d and r['method']==m]
            for key in ['ACC','NMI','PUR']:
                x = np.array([float(r[key]) for r in subset])
                assert np.isfinite(x).all()
                writer.writerow([d,m,len(x),key,x.mean(),x.std(ddof=1)])


if __name__ == '__main__':
    main()
