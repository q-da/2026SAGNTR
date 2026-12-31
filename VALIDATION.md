# Local validation

The public entry points were tested with MATLAB R2023a in single-threaded mode. Each check used all three metrics (ACC, NMI and purity) and compared them with the supplied CSVs.

| Check | Coverage | Result |
|---|---|---|
| Synthetic example | 32 images, 4 classes | Passed in 79 sweeps |
| Main SAGNTR run | All ten datasets at seed 11 | Maximum discrepancy below 1e-12 percentage points |
| Repeated main and ablation fits | YALE at seeds 11 and 101, seven methods | Maximum discrepancy below 1e-12 percentage points |
| Fixed evaluation | YALE at budget 3, seed 33001 and Fashion-MNIST at budget 1, seed 33002, both models | Maximum discrepancy below 1e-12 percentage points |
| CSV analysis | 10 primary, 54 ablation and 48 supervision contrasts | Verified all three Holm families |
| Rank analysis | Seven and eight methods | Friedman statistics 39.00 and 40.43 |
| Plots | Figures 3 to 5 | Three EPS files generated from the archives |

These refits are spot checks. The archived score analysis covers the full study. A fresh fit of every seed and every baseline was outside this validation.
