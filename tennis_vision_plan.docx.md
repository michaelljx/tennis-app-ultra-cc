

| TENNIS VISION 网球击球动作识别系统 产品技术开发方案（执行版） ──────────────────────────── 识别正手 · 反手 · 发球 · 截击  /  iOS 移动端  /  三阶段 11 周交付 版本 V1.0  |  2026  |  机密文件 |
| ----- |

| 文档状态 | 正式执行版 — 可直接进入开发流程 | 2026 Q2 |
| :---- | :---- | :---- |
| **目标平台** | iOS（iPhone 12+）  |  后端 Python 训练服务器 | Swift / Python |
| **总工期** | 11 周  /  3 个阶段  /  精度目标 ≥ 90% | MVP 优先 |

| 00  方案总览 |
| :---- |

## **核心设计哲学**

本方案采用「三方案融合」策略，在精度、功耗、工程复杂度三者之间取最优解：

| 关键设计决策 iOS 原生骨骼提取（VNDetectHumanBodyPoseRequest，ANE 加速）+ 音频哨兵事件驱动（低功耗触发）+ CTR-GCN 分类器（精度 ≥ 90%）+ AimCLR 自监督预训练（解决无标注数据瓶颈）+ MAML 个人适配（40 样本即可完成个性化校准） |
| :---- |

## **方案架构一览**

| 模块 | 技术选型 | 解决的核心痛点 | 替换理由 |
| ----- | ----- | ----- | ----- |
| 骨骼提取 | VNDetectHumanBodyPoseRequest | 快速挥拍关键点丢失 / ANE 零拷贝 | 替换 MediaPipe：省电 40%+，无 C++ 桥接 |
| 事件触发 | 音频 1D-CNN 哨兵 \+ VNDetectTrajectoriesRequest | 空挥误识别（假阳性） | 视觉管线平时休眠，仅击球声唤醒 |
| 动作分类 | CTR-GCN（CoreML INT8 量化，≈1.5MB） | 阈值规则无法泛化个体差异 | 替换环形缓存漏斗规则引擎 |
| 数据策略 | AimCLR 自监督预训练 \+ 主动学习 | 只有未标注视频素材 | 标注量减少 60%，自动选最有价值样本 |
| 个人适配 | MAML 快速微调 | 不同球员动作风格差异 | 新用户 40 次击球后完成个性化 |
| 部署格式 | CoreML .mlpackage \+ ONNX 中间层 | iOS/未来跨平台 | 一次训练，多端导出 |

## **三阶段交付路线图**

| 阶段 | 工期 | 核心目标 | 交付物 | 精度目标 |
| ----- | ----- | ----- | ----- | ----- |
| P1：基线验证 | 第 1-3 周 | 跑通数据管线 \+ BiLSTM 基线分类 | 标注工具 \+ 500 片段数据集 \+ iOS Demo | ≥ 80% |
| P2：模型升级 | 第 4-7 周 | CTR-GCN 替换 BiLSTM \+ 音频哨兵集成 | CoreML 模型包 \+ 事件驱动 SDK | ≥ 90% |
| P3：生产加固 | 第 8-11 周 | MAML 个人适配 \+ 报告生成 \+ 压测 | 完整 iOS App \+ 后台管理 \+ 上线包 | ≥ 93% |

| 01  数据管线 |
| :---- |

## **1.1  数据现状与目标**

当前状态：有未标注的原始网球视频素材，无任何标签。目标：最终形成 2,000+ 已标注击球片段数据集，同时利用全部未标注素材做自监督预训练。

| 数据策略核心原则 先用 AimCLR 把所有未标注骨骼序列变成有价值的预训练资产，再用主动学习选出「最值得标注」的 200-500 个样本，用最小标注成本换取最大精度提升。 |
| :---- |

## **1.2  数据采集规范**

**视频采集要求（固定摄像头模式）：**

* 摄像头位置：球场侧面（网柱延长线方向），距球场基线 3-5m，高度 1.2-1.5m

* 分辨率：最低 1080p / 30fps，推荐 1080p / 60fps（减少快速挥拍模糊）

* 曝光控制：手动锁定曝光，避免自动曝光导致明暗变化影响骨骼检测

* 覆盖要求：每名球员各类型击球各至少录制 30 次，包括正手、反手、发球、截击及空挥练习（作为负样本）

* 场景多样性：晴天、阴天、室内灯光各场景均需覆盖

## **1.3  标注工具技术规范**

推荐使用 Label Studio（开源）搭建内部标注平台，配置如下：

* 标注类型：时间轴片段标注（Segment），标签类别：正手击球 / 反手击球 / 发球 / 截击 / 无效动作

* 标注单位：以「击球事件」为单位，每个片段含击球前 1.0s 至击球后 0.5s（共 1.5s 窗口）

* 质量控制：双人交叉复核，分歧样本由第三人仲裁；系统自动过滤时长异常片段

* 导出格式：JSON（含 video\_path, stroke\_type, start\_frame, end\_frame, annotator\_id, confidence）

**标注加速工具：**

* 第一批 200 样本：人工完整标注，建立标准参考集

* 后续批次：用当前模型生成「伪标签」，标注人员仅需审核 \+ 修正，标注效率提升 3-5 倍

* 主动学习接口：每轮训练后，系统自动输出「不确定性最高的 50 个片段」优先队列供下一轮标注

## **1.4  骨骼序列提取流程**

**批量预处理脚本（Python，服务器端）：**

* Step 1：视频解帧（ffmpeg，输出 PNG 序列）

* Step 2：RTMPose-m（ONNX Runtime）提取每帧 17 个 COCO 关键点坐标及置信度

* Step 3：输出格式：(T, J, C) 张量，T \= 帧数，J \= 17，C \= 3（x, y, confidence）

* Step 4：归一化处理：髋关节中心化 \+ 骨骼长度归一化（上臂 \= 1 单位）

* Step 5：时序对齐：以标注的击球帧为 t=0，向前截取 30 帧（1s/30fps），向后截取 15 帧（0.5s）= 45 帧窗口

* Step 6：存储为 .npz 格式（骨骼序列 \+ 标签 \+ 元数据）

## **1.5  数据增强策略**

以下增强在训练时在线执行（torchvision transforms 风格），不预先生成增强版本：

| 增强类型 | 参数 | 目的 | 注意事项 |
| ----- | ----- | ----- | ----- |
| 旋转扰动 | ±17° 随机旋转 | 模拟摄像头轻微偏角 | 旋转中心设为髋关节中点 |
| 高斯噪声 | σ \= 0.01\~0.05 随机 | 模拟 VNDetect 关键点抖动 | 施加在归一化后的坐标上 |
| 时间拉伸 | 速度因子 \[0.8, 1.2\] | 模拟不同球员挥拍速度差异 | 用插值保持帧数 \= 45 |
| 水平镜像 | p \= 0.5 翻转 | 正反手标签需同步交换 | ✦ 翻转后 forehand ↔ backhand |
| 关节 Dropout | 随机屏蔽 1-2 个关节 | 模拟 VNDetect 关键点偶发丢失 | 仅屏蔽非核心关节 |
| 骨骼扰动 | 单骨骼长度 ±10% | 模拟体型多样性 | 按比例缩放子节点 |

| 02  机器学习模型 |
| :---- |

## **2.1  自监督预训练（AimCLR）**

在进行有监督训练之前，先利用所有未标注的骨骼序列做自监督预训练，学习通用的动作表征。此步骤是解决标注数据稀缺问题的核心。

**AimCLR 训练配置：**

* 框架：PyTorch，参考官方实现 github.com/Levigty/AimCLR

* 输入：所有未标注视频的归一化骨骼序列（无需任何标签）

* 增强策略：极端增强（Extreme Augmentation）—— 对同一序列生成「弱增强」和「强增强」两个视图做对比学习

* 主干网络：ST-GCN（后续替换为 CTR-GCN 主干）

* 训练时长：单 GPU（RTX 3090）约 4-6 小时完成预训练

* 输出：预训练 Encoder 权重（.pth 文件），用于初始化下游分类模型

| 为什么先做自监督预训练？ 未加预训练的 CTR-GCN 需要 1000+ 标注样本才能收敛；加载 AimCLR 预训练权重后，仅需 200-400 个标注片段即可达到同等精度，直接将标注工作量降低 60%。 |
| :---- |

## **2.2  主分类模型（CTR-GCN）**

CTR-GCN（Channel-wise Topology Refinement GCN，ICCV 2021）是当前骨骼动作识别领域精度最高、参数量合理的工程首选。

**模型配置：**

* 输入形状：(N, C, T, V, M) \= (batch, 3, 45, 17, 1)，其中 C 包含 x/y/confidence

* 图拓扑：COCO 17 关键点邻接矩阵（含空间连接 \+ 时间连接）

* 网络深度：单流（Joint 输入），10 层 TCN-GCN 交替块

* 输出：5 类 Softmax 概率（正手 / 反手 / 发球 / 截击 / 无效动作）

* 参数量：1.46M（单流），INT8 量化后 ≈ 0.37M 有效存储，模型文件约 1.5MB

* 损失函数：Focal Loss（γ=2，α=0.25），重点学习难区分边界样本

**训练超参数：**

| 超参数 | 值 | 说明 |
| ----- | ----- | ----- |
| Batch Size | 64 | GPU 显存 ≥ 8GB 即可 |
| Learning Rate | 0.1 → cosine decay | SGD \+ Nesterov momentum |
| Epochs | 80（早停 patience=15） | 加载预训练权重后收敛更快 |
| Weight Decay | 0.0004 | L2 正则防过拟合 |
| Warmup | 前 5 epoch 线性升温 | 稳定预训练权重的微调 |
| 验证集比例 | 20% 随机划分 | 按球员 ID 划分，防数据泄露 |

## **2.3  假阳性控制：三级防线**

**第一级 — 5 类显式建模（最核心）：**

分类任务从 4 类扩展为 5 类，新增「无效动作」类。刻意收集空挥练习、热身动作、奔跑转身、捡球等负样本，让模型显式学习「什么不是击球」。

**第二级 — 音频 \+ 视觉双信号锁定：**

只有音频哨兵检测到击球声（第一触发）AND VNDetectTrajectoriesRequest 检测到球轨迹折返（第二验证），才确认为真实击球事件。两者任一未触发则忽略。

**第三级 — 时序 Soft-NMS：**

对所有候选事件执行时序软化非极大值抑制（时序 IoU 阈值 0.85），防止同一次击球被多个重叠滑窗重复计数。

## **2.4  MAML 个人适配**

问题：不同球员的击球风格差异导致通用模型在个别用户上精度下降 5-15%。解决方案：在初次使用时，让用户打 40 次标准击球（正手/反手/发球/截击各 10 次），用 MAML 对模型做快速个人微调。

**实施细节：**

* 预训练阶段：在多球员数据集上用 MAML 外循环训练，学习「易于适配的初始化参数」

* 适配阶段（用户端）：新用户打 40 次球，App 提取骨骼序列后上传服务器

* 微调时间：5 步梯度更新，服务器端约 30-60 秒完成，下发个性化模型包

* 个性化模型存储：用户维度模型 delta 存储（仅存储与通用模型的权重差值，体积 \< 500KB）

## **2.5  模型评估指标**

| 指标 | 计算方式 | 阶段目标 | 生产目标 |
| ----- | ----- | ----- | ----- |
| Top-1 准确率 | 4 类击球正确分类率 | ≥ 80%（P1） | ≥ 93%（P3） |
| 假阳性率（FPR） | 空挥被识别为击球的比例 | ≤ 20%（P1） | ≤ 5%（P3） |
| 漏报率（FNR） | 真实击球被漏掉的比例 | ≤ 15%（P1） | ≤ 8%（P3） |
| 类别 F1（各类） | 正手/反手/发球/截击各类 F1 | 各类 ≥ 0.75 | 各类 ≥ 0.90 |
| 推理延迟（设备） | iPhone 14 Pro 端到端延迟 | ≤ 200ms | ≤ 100ms |
| 个人适配增益 | MAML 微调后精度提升 | — | ≥ 3% 提升 |

| 03  iOS 端架构设计 |
| :---- |

## **3.1  整体管线架构**

核心设计原则：平时极低功耗（仅音频线程运行），击球发生时才唤醒视觉管线，全程异步不阻塞主线程 UI。

| 功耗设计要点 iPhone 持续运行 MediaPipe 逐帧推理会导致 5-8 分钟发热降频。本方案音频线程功耗 \< 0.5%，视觉管线仅在检测到击球声后运行约 0.15s，全场比赛（2 小时）视觉推理总激活时长 \< 3 分钟。 |
| :---- |

**五级异步管线（DispatchQueue 隔离）：**

1. 级别 1 — 音频哨兵线程（常驻，低优先级后台队列）

   * 持续采样麦克风音频（16kHz，缓冲 20ms）

   * 1D-CNN 音频分类器（CoreML，\< 1MB）实时推理，检测「击球声」事件

   * 检测到击球声 → 向主调度器发送 TriggerEvent(timestamp)

2. 级别 2 — 视频缓冲环（常驻，低帧率模式 15fps 采集）

   * 使用 AVCaptureSession 维护过去 2s 的滑动视频缓存（环形 Buffer）

   * 正常状态下不做任何视觉推理（省电模式）

   * 收到 TriggerEvent → 激活缓存快照（锁定当前 \+ 过去 1.5s 帧）

3. 级别 3 — 轨迹验证（触发后，并发队列）

   * 调用 VNDetectTrajectoriesRequest（苹果原生，ANE 加速）

   * 检测已锁定帧序列中是否存在抛物线折返（球速向量方向突变 \> 45°）

   * 通过验证 → 继续；未通过 → 丢弃该 TriggerEvent，重置监听状态

4. 级别 4 — 骨骼提取 \+ 分类（验证通过后，高优先级并发队列）

   * VNDetectHumanBodyPoseRequest 提取 1.5s 窗口内的骨骼序列（ANE 加速）

   * 归一化处理（髋关节中心化 \+ 骨骼长度归一化）

   * CTR-GCN CoreML 模型推理（INT8 量化，ANE 执行）

   * 输出：stroke\_type（枚举）+ confidence（0.0-1.0）+ timestamp

5. 级别 5 — 结果写入 \+ UI 更新（主队列，Publish 到 SwiftUI）

   * 写入本地 SQLite 数据库（StrokeRecord 表）

   * 更新 @Published 状态变量，触发 SwiftUI 视图刷新

   * 置信度 \< 0.6 的结果标记为「待确认」，在 UI 中显示为灰色

## **3.2  音频哨兵模型**

**采集规范：**

* 正样本：录制 500+ 次真实击球声（正手、反手、发球、截击各类）

* 负样本：脚步声、背景环境音、说话声、其他体育声音（约 1000 样本）

* 难负样本：球拍敲地声、球落地声、拍击包声（约 200 样本，容易误触发）

**模型架构：**

* 输入：20ms 音频帧，FFT 变换为 40 维 MFCC 特征

* 网络：3 层 1D-CNN（32/64/128 channels）+ GlobalAvgPool \+ FC(2)

* 输出：\[击球声概率, 背景概率\]，阈值 0.85 触发

* 模型体积：\< 800KB（已量化），在 Apple Neural Engine 上推理延迟 \< 2ms

## **3.3  CoreML 模型规格**

| 模型 | 输入 | 输出 | 量化 | 大小 | ANE 支持 |
| ----- | ----- | ----- | ----- | ----- | ----- |
| audio\_sentinel.mlpackage | Float32\[1,40\]（MFCC） | Float32\[1,2\]（概率） | INT8 | \< 1MB | 是 |
| ctrgcn\_stroke.mlpackage | Float32\[1,3,45,17\]（骨骼序列） | Float32\[1,5\]（类别概率） | INT8 | ≈ 1.5MB | 是 |
| maml\_delta\_{uid}.mlpackage | 同上（个性化权重） | Float32\[1,5\] | FP16 | \< 500KB | 是 |

**模型转换流程（Python）：**

* Step 1：PyTorch 训练完成 → 导出 ONNX（opset 17）

* Step 2：coremltools 5.x 将 ONNX 转换为 CoreML（ct.convert，compute\_units=ALL）

* Step 3：ct.optimize.coreml.linear\_quantize\_weights 执行 INT8 量化

* Step 4：xcrun coremlc compile 编译为 .mlmodelc 包含在 App Bundle

* Step 5：Instruments Neural Engine Profiler 验证 ANE 实际激活

## **3.4  数据模型（SQLite Schema）**

| 表名 | 字段 | 说明 |
| ----- | ----- | ----- |
| session | id, date, duration, venue, player\_id, total\_strokes | 一次训练/比赛的完整记录 |
| stroke\_record | id, session\_id, timestamp, stroke\_type, confidence, frame\_path, is\_confirmed | 单次击球记录 |
| player\_profile | id, name, handedness, maml\_model\_version, last\_calibration\_at | 球员个人信息及模型版本 |
| annotation\_feedback | stroke\_id, original\_type, corrected\_type, submitted\_at | 用户修正记录（上传训练数据） |

## **3.5  隐私与数据安全**

* 视频帧不离开设备：骨骼序列提取完成后立即丢弃原始帧

* 云端上传仅包含：归一化骨骼坐标序列（无法还原视频内容）+ 标签 \+ 设备匿名 ID

* 用户修正反馈：需明确同意授权后才上传，默认关闭

* 音频数据：仅处理 MFCC 特征，原始音频不存储不上传

* 本地数据加密：SQLite 使用 SQLCipher 加密存储

| 04  三阶段执行计划 |
| :---- |

| P1 | 基线验证阶段（第 1-3 周） 目标：跑通数据管线，建立 BiLSTM 基线，精度 ≥ 80% |
| :---: | :---- |

### **Week 1：数据采集与标注基础设施**

* 搭建 Label Studio 标注平台（Docker 部署，内网访问）

* 制定标注规范文档，完成 2 名标注人员培训

* 采集第一批视频素材：至少 3 名球员，每人每类击球 30 次，覆盖正手/反手/发球/截击/空挥

* 对第一批视频运行 RTMPose-m（ONNX Runtime）批量骨骼提取，输出 .npz 文件

* 人工标注 200 个击球片段（50 个/每类），作为第一批金标准数据集

### **Week 2：预训练 \+ BiLSTM 基线**

* 对所有未标注骨骼序列运行 AimCLR 自监督预训练（服务器后台，约 4-6 小时）

* 用 200 标注样本训练 BiLSTM 基线（2 层，hidden=128，5 类分类）

* 实现髋关节中心化 \+ 骨骼长度归一化预处理

* 验证集（20%）上计算 Top-1 准确率、各类 F1，与阈值规则方案对比

* 输出：精度对比报告，决定是否提前推进 CTR-GCN

### **Week 3：iOS Demo \+ 集成验证**

* 创建 iOS Xcode 项目（Swift，SwiftUI，最低版本 iOS 16）

* 集成 VNDetectHumanBodyPoseRequest，实现实时骨骼可视化覆盖层

* 将 BiLSTM 转换为 CoreML，集成到 App，验证端到端推理延迟

* 实现基础 UI：录制按钮 \+ 击球计数显示 \+ 类型标签

* 在真实球场环境下进行第一次功能测试，收集 Edge Cases

| P1 阶段 Go/No-Go 标准 验证集准确率 ≥ 80%  AND  iOS App 推理延迟 ≤ 200ms  AND  无明显崩溃或热节流问题。三项全部满足则进入 P2。 |
| :---- |

| P2 | 模型升级阶段（第 4-7 周） 目标：CTR-GCN 替换 BiLSTM，集成音频哨兵，精度 ≥ 90% |
| :---: | :---- |

### **Week 4：数据扩充 \+ CTR-GCN 训练**

* 运行主动学习模块：BiLSTM 对全量未标注数据推理，输出不确定性最高的 200 片段

* 人工标注主动学习推荐的 200 片段（总标注量提升至 400）

* 在 AimCLR 预训练权重基础上微调 CTR-GCN（单流 Joint 输入）

* 应用全套数据增强（旋转 / 噪声 / 时间拉伸 / 水平镜像 / 关节 Dropout）

* 执行 Focal Loss 训练（γ=2，α=0.25），重点提升截击类 F1（通常最难区分）

### **Week 5：音频哨兵开发**

* 采集音频数据集：500 击球声 \+ 1000 负样本 \+ 200 难负样本

* 训练 1D-CNN 音频分类器，目标验证集 AUC ≥ 0.95

* 转换为 CoreML INT8 量化模型，验证 ANE 推理延迟 \< 2ms

* iOS 端实现：AVAudioEngine 音频采集 → MFCC 特征提取 → CoreML 推理

* 测试误触发率：连续播放 10 分钟环境音，统计错误触发次数 ≤ 5 次/分钟

### **Week 6：事件驱动管线集成**

* 实现完整的 5 级异步管线（详见 3.1 节）

* 集成 VNDetectTrajectoriesRequest 球轨迹验证层

* 实现环形视频缓冲（2s 窗口，15fps 低功耗采集）

* 集成 CTR-GCN CoreML 模型，替换 BiLSTM

* 实现时序 Soft-NMS（防重复计数）

### **Week 7：压力测试 \+ 功耗优化**

* 在 iPhone 12/13/14/15 真机上测试持续 2 小时使用的温度和帧率变化

* 使用 Instruments（Energy Log \+ GPU Driver）测量各模块功耗占比

* 目标：2 小时使用电量消耗 ≤ 30%（仅 App，不含屏幕）

* 优化热节流对策：检测到 iPhone 降频时自动切换为「仅音频触发」的超省电模式

* 完成第二次球场实测，对比 P1 精度提升和假阳性改善

| P2 阶段 Go/No-Go 标准 CTR-GCN 验证集准确率 ≥ 90%  AND  假阳性率 ≤ 10%  AND  2 小时续航电量消耗 ≤ 30%  AND  所有测试机型无 Thermal Throttling 崩溃。 |
| :---- |

| P3 | 生产加固阶段（第 8-11 周） 目标：MAML 个人适配 \+ 完整 App \+ 上线就绪，精度 ≥ 93% |
| :---: | :---- |

### **Week 8：MAML 个人适配**

* 在多球员数据集（≥ 5 名球员）上训练 MAML 外循环

* 实现「新用户校准」流程：App 引导用户完成 40 次标准击球（各类 10 次）

* 服务端接收骨骼序列 → 5 步梯度更新 → 下发个性化 delta 模型

* A/B 测试验证：MAML 个性化 vs 通用模型，验证 ≥ 3% 精度提升

* 实现模型版本管理：用户端存储个性化模型版本号，自动更新

### **Week 9：完整 App UI/UX**

* 主界面：实时击球计数仪表盘（正手/反手/发球/截击 4 象限显示）

* 录制界面：摄像头预览 \+ 骨骼可视化叠加层（调试模式可开启）

* Session 报告：训练统计图表（各类击球占比、时间分布、连击记录）

* 历史对比：多个 Session 纵向对比图

* 手动修正：用户可点击任意击球记录修改分类，修正数据自动上传（含授权）

* 设置：校准重置、调试模式开关、数据授权管理

### **Week 10：安全审查 \+ 测试**

* 隐私审查：确认视频帧本地销毁、云端仅传骨骼坐标、音频不存储

* App Store 合规：隐私政策、相机/麦克风权限描述、数据使用说明

* 边缘案例测试：逆光、夜间补光、多人同框、球员靠近摄像头等场景

* 性能测试：iPhone 12（A14）最低配置全功能测试

* Beta 测试：5-10 名真实球员使用，收集反馈

### **Week 11：上线准备**

* App Store Connect 配置：截图、描述、关键词、年龄分级

* TestFlight 外部测试（100 名用户），收集崩溃报告

* 后台监控系统：模型推理日志、异常统计、用户反馈聚合

* 灰度策略：首周 20% 用户流量 → 观察 Crash Rate ≤ 0.1% 后全量放开

* 数据飞轮启动：上线后通过用户修正反馈持续迭代模型（每 4 周一次 retraining）

| P3 阶段上线标准 CTR-GCN \+ MAML 准确率 ≥ 93%  AND  TestFlight Crash Rate ≤ 0.1%  AND  App Store 审核通过  AND  Beta 用户 NPS ≥ 40。 |
| :---- |

| 05  技术栈与开源资源 |
| :---- |

## **5.1  完整技术栈**

| 层级 | 组件 | 技术选型 | 许可证 |
| ----- | ----- | ----- | ----- |
| iOS 端 | 骨骼提取 | Apple Vision VNDetectHumanBodyPoseRequest | Apple 私有 API |
| iOS 端 | 轨迹检测 | Apple Vision VNDetectTrajectoriesRequest | Apple 私有 API |
| iOS 端 | 音频采集 | AVAudioEngine \+ AVCaptureSession | Apple 私有 API |
| iOS 端 | 模型推理 | CoreML（ANE/GPU/CPU 自动调度） | Apple 私有 API |
| iOS 端 | UI 框架 | SwiftUI \+ Combine | Apple 私有 API |
| iOS 端 | 本地存储 | SQLite \+ SQLCipher | MIT |
| 训练服务器 | 骨骼提取 | RTMPose-m（MMPose） | Apache 2.0 |
| 训练服务器 | 自监督预训练 | AimCLR（PyTorch） | MIT |
| 训练服务器 | 动作分类 | CTR-GCN（PyTorch） | MIT |
| 训练服务器 | 骨骼动作框架 | PYSKL（OpenMMLab） | Apache 2.0 |
| 训练服务器 | 模型转换 | coremltools 5.x \+ ONNX | BSD / MIT |
| 数据标注 | 标注平台 | Label Studio（Docker） | Apache 2.0 |
| 后端服务 | API 框架 | FastAPI（Python） | MIT |
| 后端服务 | 数据库 | PostgreSQL \+ TimescaleDB | PostgreSQL License |
| 后端服务 | 模型服务 | Triton Inference Server | BSD |

## **5.2  关键开源项目**

| 项目 | GitHub 地址 | 用途 |
| ----- | ----- | ----- |
| PYSKL | github.com/kennymckormick/pyskl | CTR-GCN 训练框架，含自定义数据集教程 |
| CTR-GCN | github.com/Uason-Chen/CTR-GCN | ICCV 2021 官方实现，NTU60 准确率 92.4% |
| AimCLR | github.com/Levigty/AimCLR | AAAI 2022，骨骼自监督对比学习 |
| MMPose | github.com/open-mmlab/mmpose | RTMPose-m 服务端骨骼提取 |
| Label Studio | github.com/heartexlabs/label-studio | 开源数据标注平台 |
| InfoGCN | github.com/stnoah1/infogcn | 备选精度更高模型（CVPR 2022） |

| 06  风险管控 |
| :---- |

| 风险项 | 概率 | 影响 | 应对策略 |
| ----- | ----- | ----- | ----- |
| VNDetectTrajectoriesRequest 在训练场（多球）场景误触发 | 中 | 高 | 增加速度矢量方向突变幅度阈值（\> 60°）；必要时降低为仅音频触发 |
| 标注数据不足（\< 200 样本时精度低） | 中 | 高 | 优先跑 AimCLR 预训练；使用主动学习最大化每个标注样本的价值 |
| iPhone 12（A14）上 CTR-GCN 推理超时 | 低 | 中 | 提前在 iPhone 12 实机测试；备用方案：降级为 BiLSTM（速度 2× 但精度 \-5%） |
| 不同球场声学环境导致音频哨兵误触发率高 | 中 | 中 | 每次使用前 30 秒环境噪声校准；动态调整触发阈值 |
| 截击动作样本稀缺（训练场训练少） | 高 | 中 | 专项采集截击动作视频；考虑从公开网球视频数据集（EGO4D）补充 |
| App Store 隐私审查拒绝（相机/麦克风常驻） | 低 | 高 | 在权限描述中明确「仅训练时使用」；音频处理在本地完成，不上传 |

## **6.1  技术降级预案**

若主方案遇到不可预期的技术障碍，以下降级路径可保证项目继续推进：

* 骨骼提取降级：VNDetectHumanBodyPoseRequest → MediaPipe（精度 \-5%，功耗 \+30%）

* 分类模型降级：CTR-GCN → BiLSTM（精度 \-8%，推理速度 \+2×）

* 触发机制降级：音频 \+ 轨迹双信号 → 仅音频单信号（假阳性率 \+5%）

* 个人适配降级：MAML → 简单 Fine-tuning（需要更多校准数据，50 次击球）

| 07  里程碑与验收标准 |
| :---- |

| 里程碑 | 时间节点 | 验收标准 | 输出物 |
| ----- | ----- | ----- | ----- |
| M1：数据基础设施就绪 | Week 1 末 | Label Studio 可用，200 片段标注完成，RTMPose 批量提取无误 | 标注数据集 v1.0，骨骼序列 .npz 文件 |
| M2：BiLSTM 基线通过 | Week 2 末 | 验证集 Top-1 ≥ 80%，各类 F1 ≥ 0.70 | 模型权重，精度报告 |
| M3：iOS Demo 可演示 | Week 3 末 | 真机流畅运行，延迟 ≤ 200ms，无崩溃 | Xcode 项目，TestFlight 链接 |
| M4：CTR-GCN 训练完成 | Week 4 末 | 验证集 Top-1 ≥ 88%，各类 F1 ≥ 0.82 | CTR-GCN 权重，ONNX 文件 |
| M5：音频哨兵集成 | Week 5 末 | AUC ≥ 0.95，误触发 ≤ 5 次/分钟 | CoreML 音频模型包 |
| M6：P2 精度目标达成 | Week 7 末 | 端到端 Top-1 ≥ 90%，假阳性 ≤ 10%，2h 电耗 ≤ 30% | 完整 iOS SDK，压测报告 |
| M7：MAML 校准系统上线 | Week 8 末 | 个性化精度提升 ≥ 3%，校准流程 ≤ 10 分钟 | 服务端 MAML API，个性化模型管理 |
| M8：App 上线就绪 | Week 11 末 | TestFlight Crash Rate ≤ 0.1%，NPS ≥ 40，App Store 审核通过 | 上架包，运营手册 |

| 附录  参考资料与技术来源 |
| :---- |

## **学术论文**

* Chen Y. et al., CTR-GCN: Channel-wise Topology Refinement Graph Convolution for Skeleton-Based Action Recognition. ICCV 2021\.

* Guo T. et al., AimCLR: Contrastive Learning from Extremely Augmented Skeleton Sequences for Self-supervised Action Recognition. AAAI 2022\.

* Finn C. et al., Model-Agnostic Meta-Learning for Fast Adaptation of Deep Networks. ICML 2017\.

* Jiang B. et al., RTMPose: Real-Time Multi-Person Pose Estimation based on MMPose. arXiv 2303.07399.

* Li M. et al., PYSKL: Towards Good Practices for Skeleton Action Recognition. ACMMM 2022\.

## **开源项目**

* PYSKL: github.com/kennymckormick/pyskl （Apache 2.0）

* CTR-GCN: github.com/Uason-Chen/CTR-GCN （MIT）

* AimCLR: github.com/Levigty/AimCLR （MIT）

* MMPose: github.com/open-mmlab/mmpose （Apache 2.0）

* Label Studio: github.com/heartexlabs/label-studio （Apache 2.0）

## **Apple 官方文档**

* VNDetectHumanBodyPoseRequest — Apple Developer Documentation

* VNDetectTrajectoriesRequest — Apple Developer Documentation

* Core ML Model Compression — developer.apple.com/documentation/coreml

* AVAudioEngine — developer.apple.com/documentation/avfaudio

| 文档说明 本方案基于经过验证的开源实现和 Apple 官方 API，所有技术选型均有公开基准数据支撑。各模块设计已考虑 iOS 平台的功耗、隐私和 App Store 合规要求。执行过程中如遇技术障碍，请参考第 6 节降级预案。 |
| :---- |

*— 文档结束 —*