 成员 Type Def 定义清单

Type Def（类型定义）就是 `.ctl` 文件，是几个 VI 之间共用的"数据模板"。所有簇必须来自同一个 `.ctl`，否则 LabVIEW 会报"连线类型不匹配"。

指导书规定这五个 Type Def 由组长 A 创建，存在 `Typedef/`。**如果组长已经建好发给你，直接用，不用自己建**；如果没给，照下面的清单自己建。

---

## 怎么建一个 Type Def

1. 前面板放一个 `Cluster`（簇）
2. 往里按顺序列出字段控件，类型和名字照下表填
3. 右键这个簇 → `Make Type Def` → 保存到 `Typedef/`
4. 以后所有 VI 里用到这个结构，都从 `Typedef/` 拖这个 `.ctl`，不要自己另建簇

在框图里用 `Bundle by Name`（打包）和 `Unbundle by Name`（解包）访问字段，**别用 By Position**，顺序变了也不会错。

---

## 1. KNNModel.ctl（你主要用的）

| 字段 | 类型 | 说明 |
|---|---|---|
| TrainZ | 2D DBL | 标准化后的训练矩阵，N×12 |
| TrainLabels | 1D I32 | 训练标签，长度 N |
| Mu | 1D DBL | 12 维均值 |
| Sigma | 1D DBL | 12 维标准差 |
| K | I32 | 近邻数，5 |

- **谁输出**：你的 `KNN_Train.vi` 用 `Bundle by Name` 打包这 5 个字段
- **谁输入**：`KNN_Predict.vi`、`Evaluate_Dataset.vi` 用 `Unbundle by Name` 取字段

## 2. AnalysisResult.ctl（你和 C 共用）

| 字段 | 类型 | 说明 |
|---|---|---|
| FeatureVector | FeatureVector.ctl（嵌套） | 12 维特征 |
| PreviewFrequency | 1D DBL | 预览频率 |
| PreviewMagnitude | 1D DBL | 预览幅值 |
| PredictionID | I32 | 预测类别 |
| VoteRatio | DBL | 投票比例 |
| MinDistance | DBL | 最近距离 |
| Status | String | Known / Unknown |

- **谁更新**：C 填前三个字段，你填后四个（PredictionID、VoteRatio、MinDistance、Status）

## 3. SystemSettings.ctl（四人共用）

| 字段 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| FrameLength | I32 | 400 | 帧长，25 ms |
| Hop | I32 | 200 | 帧移，12.5 ms |
| NFFT | I32 | 512 | FFT 点数 |
| K | I32 | 5 | 近邻数 |
| VoteThreshold | DBL | 0.6 | 投票比例阈值 |
| DistanceThreshold | DBL | — | 距离阈值，可先禁用 |

- 你从里面取 `K` 和 `VoteThreshold`，别自己写死常数

## 4. FeatureVector.ctl

| 字段 | 类型 | 说明 |
|---|---|---|
| Values | 1D DBL | 固定 12 维 |
| Valid | Boolean | 特征是否有效 |
| SourcePath | Path | 来源文件路径 |

- **谁输出**：C 的 `Audio_Analyze.vi`

## 5. AudioData.ctl

| 字段 | 类型 | 说明 |
|---|---|---|
| Samples | 1D DBL | 单声道采样 |
| Fs | DBL | 采样率 16000 |
| SampleCount | U32 | 采样点数 |
| Duration | DBL | 时长秒 |
| OriginalChannels | U16 | 原始通道数 |
| FilePath | Path | 文件路径 |

- **谁创建**：A；**谁填值**：B 的 `WAV_Load.vi`

---

## 固定约定（四个字段不能改）

| 项目 | 约定 |
|---|---|
| fs | 16000 Hz |
| 音频通道 | 1D DBL 单声道 |
| L（帧长） | 400 点 = 25 ms |
| H（帧移） | 200 点 = 12.5 ms |
| NFFT | 512 点 |
| FeatureVector | 固定 12 维 |
| Class ID | 0=Speech，1=Applause，2=Knocking，3=Music |

## 12 维特征顺序（所有人不得更改）

| 维度 | 意义 | 维度 | 意义 |
|---|---|---|---|
| 0 | mean(RMS) | 1 | std(RMS) |
| 2 | mean(ZCR) | 3 | std(ZCR) |
| 4 | mean(P2P) | 5 | std(P2P) |
| 6 | mean(Centroid) | 7 | std(Centroid) |
| 8 | mean(Bandwidth) | 9 | std(Bandwidth) |
| 10 | mean(Rolloff85) | 11 | std(Rolloff85) |

**注意**：E = mean(x²) 和 RMS = sqrt(E) 不是两个独立信息源。界面展示可以用"短时能量"，但分类向量只保留 RMS，不重复加能量。

---

## 常见错误

- **"连线类型不匹配"**：两个 VI 用了各自建的簇，而不是同一个 `.ctl`。删掉自己建的，从 `Typedef/` 拖。
- **Bundle by Name 报字段不存在**：`.ctl` 字段名拼错了（大小写、下划线），严格照上表。
- **改了 `.ctl` 后 VI 报错**：Type Def 是链接到源文件的，改字段后所有引用它的 VI 都要重新编译保存一遍。
- **别拖旧方案里的 `.ctl`**：版本可能不一致，只认 `Typedef/` 目录下这一套。
