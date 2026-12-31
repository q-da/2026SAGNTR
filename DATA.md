# Preparing benchmark data

Obtain the datasets under their respective terms. Use the same preprocessed MAT versions and source row order as the study. The dataset names alone do not identify a unique preprocessing pipeline. The [SHA-256 manifest](protocol/files.sha256) identifies the original files. A different serialization may change a digest even if the numeric arrays match. The MATLAB loader checks labels and dimensions, which alone cannot detect all within-class permutations.

Put inputs under `data/` or pass an alternate data root to the runners. Each old8 MAT contains fea and gnd. The two new directories store fea in data.mat and gnd in labels.mat. Store one class label per source image. Use nonnegative intensities. The loader performs the following transformations.

| File or directory below data/ | Image size | Orientation of fea | Selected images | Normalization |
|---|---|---|---:|---|
| old8/COIL20.mat | 32 × 32 | samples by pixels | 1440 | per image |
| old8/ORL_32x32.mat | 32 × 32 | samples by pixels | 400 | per image |
| old8/PIE_pose27.mat | 32 × 32 | samples by pixels | 1260 | per image |
| old8/GT.mat | 32 × 32 | samples by pixels | 750 | per image |
| old8/JAFFE.mat | 64 × 64 | pixels by samples | 200 | per feature before selection |
| old8/UMIST.mat | 32 × 32 | pixels by samples | 380 | per image |
| old8/Yale_32x32.mat | 32 × 32 | samples by pixels | 165 | per image |
| old8/mnist.mat | 28 × 28 | samples by pixels | 1000 | supplied values |
| new/fashion_mnist/ | 28 × 28 | samples by pixels | 1000 | per image |
| new/cifar10_gray/ | 32 × 32 | samples by pixels | 1000 | per image |

All indices are one-based. Use the entire source files. The loader applies `protocol/*_source.csv` before the split permutations. In Fashion-MNIST and grayscale CIFAR-10, the selected images are training examples 21–120 within each class of the prepared files. The first 20 per class were excluded from this evaluation.

Each `*_split.csv` contains the index into the selected pool and the recoded class. Only the first 3c labels enter the solver. Remaining labels are for scoring. In the supervision study, `*_A.csv` gives the pool from which labels are drawn and `*_B.csv` gives the fixed evaluation subset. Each column corresponds to one class.

The synthetic example and all Python analyses run without these files.

Run `python analysis/check_data.py` to check all local files, or pass another data directory as the first argument.
