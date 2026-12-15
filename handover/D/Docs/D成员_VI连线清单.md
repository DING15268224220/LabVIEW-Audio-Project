 成员 6 个核心 VI 连线清单

这份文档是照着做的操作说明，不是要交的作业。配合 `Model/` 下的人工 CSV 使用。

**怎么读**：每个 VI 分四块——端口表、前面板控件、框图步骤、核对值。框图步骤里的函数名就是 Quick Drop（Ctrl+Space）里搜的英文词。

**保存位置**：所有 VI 存到 `SubVI\`。

---

## 统一约定

- CSV 分隔符：英文半角逗号 `,`
- Class ID：0=Speech，1=Applause，2=Knocking，3=Music
- K 固定 5，VoteThreshold 固定 0.6，距离阈值先不用
- 路径做成输入控件，别写死 `D:\...`
- 错误簇从一开始就连，别到最后才补

---

## 1. Load_Numeric_Dataset.vi

**作用**：从纯数值 CSV 读回特征矩阵和标签数组。

### 端口

| 方向 | 名称 | 类型 | 说明 |
|---|---|---|---|
| 输入 | FeatureCSVPath | Path | 特征 CSV 路径 |
| 输入 | LabelCSVPath | Path | 标签 CSV 路径 |
| 输出 | Features | 2D DBL | N×12 |
| 输出 | Labels | 1D I32 | 长度 N |
| 输出 | error out | 错误簇 | 维度不匹配时报错 |

### 前面板

两个路径输入控件改名 `FeatureCSVPath` / `LabelCSVPath`；三个显示控件：`Features`（2D DBL 数组）、`Labels`（1D I32 数组）、错误簇。

### 框图步骤

1. 放两个 `Read Delimited Spreadsheet`。
   - 右键 VI → 实例选 **2D DBL**（默认可能是 1D，必须改）
   - file path 接对应路径控件
   - delimiter 填英文逗号 `,`
   - num headers 设 0（我们的 CSV 没表头）
2. 第一个 VI 的 2D data 直接接 `Features`。
3. 第二个 VI 输出 `LabelTable`（N×1）。取第 0 列：
   - `Index Array`，row 留空不接，col 接常量 0 → 得到 1D DBL
   - 接 `To I32` 转换 → `Labels`
4. 校验（这步别省，老师会看）：
   - `Array Size` 取 Features 的行数和列数
   - `Array Size` 取 Labels 的长度
   - `Case Structure` 判断：列数==12 **且** 行数==标签长度
   - 不匹配 → 输出错误（用 `Error Cluster From Error Code` 造一个错误）

### 核对

输入 `Model/test_features.csv` + `Model/test_labels.csv` → Features 是 4×12，Labels 是 `[0,0,3,2]`。

故意删掉标签文件一行 → 必须报错，不能把少掉的标签填 0。

### 易错点

- 读出来全零：CSV 有 BOM 头，或分隔符是中文逗号
- 读成 1D：多态实例选错，右键 VI 换 2D DBL
- 标签错位：Index Array 的列索引写成 1 了，必须是 0

---

## 2. KNN_Train.vi

**作用**：算训练集均值 μ、标准差 σ，把训练特征标准化，打包成模型簇。

### 端口

| 方向 | 名称 | 类型 | 说明 |
|---|---|---|---|
| 输入 | TrainX | 2D DBL | N×12 |
| 输入 | TrainLabels | 1D I32 | 长度 N |
| 输入 | K | I32 | 5 |
| 输出 | KNNModel | KNNModel.ctl | 模型簇 |
| 输出 | error out | 错误簇 | 参数不合法时报错 |

### 前面板

三个输入控件（TrainX 做个 2D 数组显示控件改成输入，TrainLabels 同理，K 数值输入）；输出放一个 `KNNModel.ctl` 的显示控件（从 Typedef 目录拖进来）。

### 框图步骤

1. 校验：N>0、TrainX 列数==12、标签长度==N、K≥1 且 K≤N。不合法走错误分支。
2. 算 `Mu[12]`：
   - 外层 For Loop 遍历列 j=0..11
   - 内层从 TrainX 取第 j 列（`Index Array`，row 留空，col=j → 1D DBL）
   - `Mean` 函数求平均 → 放进 Mu 的第 j 项
3. 算 `Sigma[12]`：
   - 同样遍历列 j
   - 取第 j 列 → 减去 Mu[j] → 每个元素自乘 → `Add Array Elements` 求和 → 除以 N → `Square Root`
   - **如果结果 < 1e-12，把它改成 1**（用 `Case Structure` 判断），避免除零出 NaN
4. 算 `TrainZ`（N×12）：
   - 双层 For Loop 遍历 i、j
   - `z_ij = (TrainX[i][j] - Mu[j]) / Sigma[j]`
   - auto-index 输出成 2D 数组
5. `Bundle by Name`：把 `TrainZ`、`TrainLabels`、`Mu`、`Sigma`、`K` 绑进 `KNNModel.ctl`。
   - 注意用 **By Name** 不是 By Position，顺序错了也能对上

### 核对

输入 `Model/train_features.csv`（16×12）+ `train_labels.csv`（16）+ K=5：

- Mu = `[3, 3, 0, 0, ..., 0]`（前两维 3，后十维 0）
- Sigma = `[2, 2, 1, 1, ..., 1]`（前两维 2，后十维 1）
- TrainZ 前两维变成 ±1，后十维全 0

### 易错点

- 矩阵形状颠倒：检查 `Transpose 2D Array`，最终必须是 N×12（16 行 12 列）
- 出现 NaN：Sigma=0 的维度没置 1
- 别在预测 VI 里重算 μ/σ

---

## 3. KNN_Predict.vi

**作用**：单个样本标准化、算欧氏距离、找 K 个最近邻、多数投票。这是最难的一个，占一半时间。

### 端口

| 方向 | 名称 | 类型 | 说明 |
|---|---|---|---|
| 输入 | Query | 1D DBL | 12 维待测向量 |
| 输入 | KNNModel | KNNModel.ctl | 模型簇 |
| 输入 | VoteThreshold | DBL | 0.6 |
| 输入 | DistanceThreshold | DBL | 先禁用，接 0 即可 |
| 输出 | PredictionID | I32 | 类别 0..3，Unknown 时为 -1 |
| 输出 | VoteRatio | DBL | maxVotes/K |
| 输出 | MinDistance | DBL | 最近距离 |
| 输出 | Status | String | Known / Unknown |

### 前面板

Query 放 1D DBL 数组输入控件；KNNModel 从 Typedef 拖；两个阈值数值输入；四个输出显示控件。

### 框图步骤

1. `Unbundle by Name` 从 KNNModel 取出 `Mu`、`Sigma`、`TrainZ`、`TrainLabels`、`K`。
2. 算 `QueryZ[12]`：
   - `Subtract` (Query - Mu) → `Divide` (/ Sigma) → QueryZ
3. 算距离数组 `Distances`：
   - For Loop 自动索引 `TrainZ` 的每一行
   - `Subtract`(QueryZ - TrainZ[i]) → `Multiply`（差值自乘）→ `Add Array Elements` → `Square Root` → d_i
   - 输出 1D DBL 数组 Distances
4. **带索引找 K 个最近邻**（这步是难点，按这个做）：
   - 把 Distances 复制一份到 `WorkingDist`
   - For Loop 执行 K 次（K=5）：
     - `Array Min & Max` 找当前最小值和它的 **index**
     - 把 index 存进 `NeighborIndices`
     - `Replace Array Subset` 把 `WorkingDist[index]` 改成 `1e9`（一个极大值）
   - 这样下一轮找最小就会跳过已经选过的
5. 取邻居标签：
   - `Index Array`(TrainLabels, NeighborIndices) → K 个 I32 标签
6. 统计四类票数：
   - For Loop 遍历 K 个标签，`Case Structure` 按 0/1/2/3 分别累加
   - 记录 `maxVotes` 和对应的 `PredictionID`
   - **平票规则先不做**（测试数据用不上）；要补的话：平票时比较各候选类的 K 邻居距离和，选小的
7. `VoteRatio = maxVotes / K`
8. `MinDistance = min(Distances)`（`Array Min & Max`）
9. `Status`：`VoteRatio < VoteThreshold` → `Unknown` 且 `PredictionID = -1`；否则 `Known`。
   - **注意 PredictionID 不能用 0 表示 Unknown，0 已经是 Speech 了**

### 核对

用 train 模型测 test 的前两维：

| 测试样本 | Query 前两维 | 预测 | VoteRatio | MinDistance | Status |
|---|---|---|---|---|---|
| 1 | [1,1] | 0 | 0.8 | 0.0 | Known |
| 2 | [5,5] | 1 | 0.8 | 0.0 | Known |
| 3 | [5,1] | 3 | 0.8 | 0.0 | Known |
| 4 | [1,5] | 2 | 0.8 | 0.0 | Known |

### 易错点

- 分类结果每次都一样：QueryZ 没用当前特征，检查输入连线
- 出现 NaN：Sigma=0 没处理
- 类别对应不上：Labels 顺序和 TrainX 行不一致
- 排序丢了索引：一定要用上面第 4 步的"替换极大值"办法，别用 `Sort 1D Array`（它会丢原始索引）

---

## 4. Evaluate.vi

**作用**：真实标签 vs 预测标签 → 混淆矩阵、准确率、每类召回率。

### 端口

| 方向 | 名称 | 类型 | 说明 |
|---|---|---|---|
| 输入 | TrueLabels | 1D I32 | 真实标签 |
| 输入 | PredLabels | 1D I32 | 预测标签，等长 |
| 输入 | ClassCount | I32 | 固定 4 |
| 输出 | ConfusionMatrix | 2D I32 | 4×4 |
| 输出 | Accuracy | DBL | 0..1 |
| 输出 | Recall | 1D DBL | 长度 4 |

### 前面板

两个 1D I32 数组输入；ClassCount 数值输入；输出一个 4×4 I32 数组显示控件、两个数值显示。

### 框图步骤

1. `Initialize Array` 建 4×4 I32 零矩阵 `C`。
2. For Loop 遍历每个样本：
   - `Index Array` 取 TrueLabels[i] 作行 r，PredLabels[i] 作列 p
   - `C[r,p] += 1`：用 `Index Array` 读出 C[r,p] → `Increment` → `Replace Array Subset` 写回
3. `Accuracy`：
   - For Loop 里比较 r==p，用 `Select` 累加 1 或 0（或者直接数对角线）
   - 正确数 / 总样本数
4. `Recall[i]`：
   - `C[i,i] / sum_j C[i,j]`
   - **如果某类测试样本数为 0（行和=0），输出 -1 表示 N/A，不能输出 100%**

### 核对

TrueLabels=`[0,0,3,2]`，PredLabels=`[0,1,3,2]`：

- 混淆矩阵：行0=`[1,1,0,0]`，行1=`[0,0,0,0]`，行2=`[0,0,1,0]`，行3=`[0,0,0,1]`
- Accuracy = 0.75
- Recall = `[0.5, -1, 1.0, 1.0]`（-1 表示 N/A，因为测试集没有真实类 1）

### 易错点

- 混淆矩阵行列反了：行=真实，列=预测，别搞反
- Accuracy > 1：把百分数和 0..1 小数重复换算了
- Recall[1] 输出 100%：行和是 0 时没走 N/A 分支

---

## 5. Evaluate_Dataset.vi

**作用**：整批测试集跑预测 + 汇总评估，直接供组长的 Main.vi 调用。

### 端口

| 方向 | 名称 | 类型 | 说明 |
|---|---|---|---|
| 输入 | TestX | 2D DBL | N×12 |
| 输入 | TestY | 1D I32 | N |
| 输入 | Model | KNNModel.ctl | 训练好的模型 |
| 输出 | PredLabels | 1D I32 | N |
| 输出 | Accuracy / Recall / ConfusionMatrix | 见 Evaluate | |

### 前面板

TestX（2D DBL 数组输入）、TestY（1D I32 数组输入）、Model（从 Typedef 拖）；输出同 Evaluate 再加 PredLabels。

### 框图步骤

1. 校验：TestX 列数==12，行数==TestY 长度。
2. For Loop 自动索引 TestX 每行 → 接 `KNN_Predict.vi` 的 Query
   - Model 接进去，VoteThreshold 接 0.6
   - 收集 `PredLabels`、`VoteRatios`、`MinDistances`
3. TestY 和 PredLabels 一起接 `Evaluate.vi` → Accuracy、Recall、ConfusionMatrix
4. 把结果写进 `results_test.csv`（见下一个 VI）

### 核对

用 `Model/test_features.csv` + `test_labels.csv` + train 模型 → 结果和 KNN_Predict 那节的表一致，Accuracy=0.75。

### 易错点

- 别用测试集调 K 或阈值，K 固定 5
- 改变测试集样本顺序，Accuracy 应该不变

---

## 6. Save_Result.vi

**作用**：把预测结果写成标准 CSV，能重新打开核对。

### 端口

| 方向 | 名称 | 类型 | 说明 |
|---|---|---|---|
| 输入 | ResultPath | Path | 输出路径 |
| 输入 | FeatureVector | 1D DBL | 12 维特征 |
| 输入 | PredictionID | I32 | 预测类别 |
| 输入 | VoteRatio | DBL | 投票比例 |
| 输入 | MinDistance | DBL | 最近距离 |
| 输入 | Status | String | Known / Unknown |

### 前面板

一个路径输入控件、一个 1D DBL 数组输入、两个数值输入、一个字符串输入。

### 框图步骤

两种写法，选一种：

**写法 A（混合文字和数字，推荐，对应 results_test.csv）**

1. `Format Into String` 把数值（PredictionID、VoteRatio、MinDistance）转成字符串
2. `Concatenate Strings` 把 file_id、true_id、pred_id、vote_ratio、min_distance、status 拼成一整行，用英文逗号隔开
3. `Write to Text File`，路径接 ResultPath
4. 表头先写一行 `file_id,true_id,pred_id,vote_ratio,min_distance,status`

**写法 B（纯数值）**

1. `Build Array` 把 12 维特征做成 1×12 的 2D 数组
2. `Write Delimited Spreadsheet`，delimiter 填英文逗号 `,`

### 核对

保存后用记事本打开 `Results/results_test.csv`，应该是 6 列，数值和前面板一致。

### 易错点

- 打开后全是一列：分隔符用了中文逗号
- 别把 `.xlsx` 扩展名给纯文本 CSV，本项目不要求 Excel 工作簿

---

## 做完之后的自查

每个 VI 单独跑一遍，确认：

- [ ] 能独立打开，不报断线错误
- [ ] 端口名和类型和 Type Def 一致
- [ ] 正常样本能跑出预期值
- [ ] 错误样本（删标签、维度不对）能报错
- [ ] 前面板截图 + 程序框图截图都存到 `Docs/Screenshots/D/`

截图命名建议：`D03_LoadNumeric_前面板.png`、`D03_LoadNumeric_框图.png`，依此类推。

整体验收是组长的事，你只要保证上面这些 VI 单独能跑、数值对得上就行。
