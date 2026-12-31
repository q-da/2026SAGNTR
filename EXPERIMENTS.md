# Experiment map

| Manuscript | Files and commands | Coverage |
|---|---|---|
| Table 2 | settings.csv and protocol/ | Final parameters, image selection and matched splits |
| Tables 3–5 and 8 | run_paper.m, run_suite.m, results/runs.csv | Refit SAGNTR. Baseline scores and original elapsed seconds are archived |
| Tables 6–7 and Figure 3 | joint.csv, rank.csv, neighborhood_screen.csv, analysis/fig3.py | Archived search results. The manuscript displays a subset of the joint screen |
| Figures 4–5 | traces.csv, scaling.csv, analysis/fig4.py and fig5.py | Relative objective and scalability. Figure 5 is replotted from the three runs per size with the earlier MNIST ranks (2,2,5) |
| Tables 9–13 | run_paper with ablate=true, ablation.csv, matrix.csv | SAGNTR, NoGraph, NoLabel, Fixed, SAGNMF and, when refinement is active, NoRefine and NoMap |
| Table 14 | locked.csv | Separate development selection and fixed evaluation, archived summaries |
| Tables 15–16 | run_budget.m, supervision.csv, supervision_tests.csv, supervision_macro.csv | Refit fixed-budget SAGNTR and SAGNMF and verify paired tests |
| Tables 17–18 | primary.csv, friedman.csv, nemenyi.csv and analysis/verify.py | Paired comparisons, average ranks, Friedman tests and Nemenyi critical differences |
| Table 19 | neural.csv | Scores on COIL20 and ORL with ten clustering starts, separate from the main rankings |

All result CSVs are under results/. The main study used seeds 11, 101, 202, 303, 404, 505, 606, 707, 808 and 909, one clustering start and 20 iterations. For the supervision study use seeds 33001–33010 and budgets 1, 2, 3, 5 and 10. ORL and YALE stop at 5. The initialization in run_budget preserves the earlier last-core draws. The fitted ranks come from settings.csv. The file budget_settings.csv records an earlier tuning study only.

The Python verifier reconstructs the paired mean differences, pointwise 95% confidence intervals, two-sided paired t tests and Holm adjustments from the split scores. The three families contain 10, 54 and 48 tests. It verifies parameter counts and both rank analyses. GNTR has four successful runs on each added dataset. The eight-method analysis uses common successful splits. The seven-method analysis uses all ten splits. Summary standard deviations use the sample denominator.

Some parameter choices used reporting results on GT, MNIST, Fashion-MNIST, grayscale CIFAR-10 and JAFFE. The development and reporting splits share image pools. These tests are exploratory. Holm adjustment does not correct for parameter selection.

Third-party baselines, neural training, full search jobs and hardware timing are not rerun by this distribution. The CSV files enable analysis of those recorded scores. Runtime depends on hardware and load.
