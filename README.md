# SAGNTR

[中文说明](README_zh.md) · [Data preparation](DATA.md) · [Experiment map](EXPERIMENTS.md) · [Validation](VALIDATION.md)

MATLAB implementation and archived experiments for **Semi-Supervised Non-Negative Tensor Ring Decomposition with Data-Optimized Neighborhood Graph Regularization for Image Clustering**.

SAGNTR learns a shared spatial basis from two tensor ring cores. A label map ties the representations of labeled images in the same class. An adaptive neighborhood graph regularizes the representations of all images. The graph rank target is checked before optional refinement of the labeled block.

## Run without datasets

Open the repository root in MATLAB and run

```matlab
demo_sagntr
```

The example builds 32 synthetic images and checks nonnegativity, label sharing, graph connectivity, unfolding order and objective reduction. It needs only base MATLAB. The paper runners also use Statistics and Machine Learning Toolbox for k-means. Tested with MATLAB R2023a. No Tensor Toolbox or external MATLAB path setup is required.

## Fit your own images

```matlab
[H, model] = sagntr(X, labels, [2 3 2], 6, 1, true, 11);
```

- Supply a finite nonnegative double array X of size height × width × images. Normalize images before calling the solver if needed.
- Use one label per image. Zero means unknown. Include at least one known label for each class 1 through c and at least one unlabeled image.
- Arguments after labels are the three ranks, neighbor count K, regularization weight, graph refinement switch and seed. The example assumes four classes. All ranks must exceed one and r1 × r3 must equal c.
- H contains one row per image in input order. The third core in model.cores uses that order. The map and weights use the label-first order model.order. model.objective contains the objective after each sweep.
- This implementation uses dense graph eigendecompositions. It stops if the initial graph misses the required component count or numerical nullity after 30 updates. Inspect data normalization and K if this happens. The projection and graph routines live in [+sagfix](+sagfix).

## Refit paper results

Prepare the authorized MAT files as described in [DATA.md](DATA.md). Run from the repository root.

```matlab
run_paper('YALE',11)                       % one main split
run_paper('YALE',11,'data',true)           % include ablations
run_budget('YALE',3,33001)                 % three labels per class
run_suite({'YALE','ORL'},[11 101],'data') % selected main runs
% run_suite()                              % all 100 SAGNTR fits
```

The runners return ACC, NMI and purity in percent. The last column gives the maximum absolute discrepancy in percentage points from the archived scores. To reduce variation, run MATLAB with `-singleCompThread`. Numerical libraries and k-means initialization may affect results. A warning about the 20-iteration k-means limit was retained in the original experiment. Do not replace seeds to remove warnings.

## Audit the archived scores locally

Python analysis reads the archived CSVs and needs no images or MATLAB. Run in a Python environment with the dependencies below.

```sh
python -m pip install -r requirements.txt
python analysis/verify.py
python analysis/fig3.py
python analysis/fig4.py
python analysis/fig5.py
```

The scripts write a summary CSV and EPS figures under `output/`. The [experiment map](EXPERIMENTS.md) distinguishes refitting from analysis of recorded results. The checks run on GitHub Actions when enabled. MATLAB fitting is separate.

## Attribution

The initial adaptive-neighbor construction follows F. Nie, X. Wang and H. Huang, *Clustering and projected clustering with adaptive neighbors* (KDD, 2014). The tensor ring formulation builds on Y. Yu et al., *Graph-regularized non-negative tensor-ring decomposition for multiway representation learning*. Please refer to the manuscript for the complete bibliography.

No benchmark images or third-party baseline source trees are distributed here. No additional software license is granted in this snapshot.
