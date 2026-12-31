# SAGNTR 论文代码与复现实验

[English](README.md) · [数据准备说明](DATA.md) · [论文图表与程序对照](EXPERIMENTS.md)

本仓库提供半监督自适应图正则化非负张量环分解的 MATLAB 实现。前两个核张量构造共享空间基，最后一个核张量的模 2 展开给出图像的低维表示。标签映射使同类已标记图像共享表示，图正则项利用图像之间的邻域关系。图的秩约束在标记子图细化之前检查。

## 快速运行

在 MATLAB 中将当前文件夹切换到仓库根目录，运行

```matlab
demo_sagntr
```

示例自动生成 32 张合成图像，无需论文数据，也无需添加第三方路径。代码会检查非负性、同类已标记图像表示的一致性、图的连通分量数和目标函数变化。测试环境为 MATLAB R2023a。论文实验中的聚类还需要 Statistics and Machine Learning Toolbox。

## 使用自己的数据

```matlab
[H, model] = sagntr(X, labels, [2 3 2], 6, 1, true, 11);
```

- X 为高 × 宽 × 图像数的非负 double 数组。请根据数据特点预先完成归一化。
- labels 每张图像一个标签，0 表示未知，1 到 c 表示已知类别。每类至少有一个标记样本，并保留未标记样本。
- 后续参数依次为三个张量环秩、近邻数、正则化权重、是否细化标记子图和随机种子。示例为四类，三个秩均大于 1，首尾两秩的乘积等于类别数。
- H 的行顺序与原始输入一致。model.cores 保存核张量，model.objective 保存各轮目标函数值，图矩阵和标签映射使用 model.order 指定的顺序。
- 若初始图在 30 次更新内未通过连通分量数和数值零特征值个数检查，程序会停止。请核查数据预处理及近邻数。

## 复现论文

仓库不包含原始图像。请按 [数据说明](DATA.md) 准备有权使用的数据，放入 data 文件夹，或向程序传入数据根目录。protocol 中保存了原始索引、主实验划分和固定评价子集。settings.csv 为论文主实验最终参数。

```matlab
run_paper('YALE',11)                       % 主实验
run_paper('YALE',11,'data',true)           % 主实验及消融对照
run_budget('YALE',3,33001)                 % 每类三个标记样本，固定评价子集
run_suite({'YALE','ORL'},[11 101],'data') % 指定数据集和划分
% run_suite()                              % 全部十个数据集的 100 次主算法实验
```

返回的 ACC、NMI 和 PUR 均以百分数表示。maxAbsDiff 为三个指标与存档值的最大绝对差，单位为百分点。批量运行会在 output 中新建结果文件。若 k-means 达到 20 次迭代上限，保留原有划分和有限结果。不同数值环境可能产生差异。

## 无数据核验

在仓库根目录打开终端，依次运行

```sh
python -m pip install -r requirements.txt
python analysis/verify.py
python analysis/fig3.py
python analysis/fig4.py
python analysis/fig5.py
```

统计脚本从逐次实验记录计算均值、样本标准差、配对检验、Holm 校正、平均排名、Friedman 检验和 Nemenyi 临界差，并检查参数量。汇总表和 EPS 图保存在 output 中。图 5 按原始计时记录重新绘制，版式可能与论文不同。

第三方基线和深度模型提供存档结果，未包含其训练源码。部分参数选择参考了正式报告划分，统计结果应按探索性结果解释。代码和数据的使用许可须由相应权利人确认。
