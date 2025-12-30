# RELION单颗粒分析Demo技术报告

**日期**: [填写日期]
**数据集**: beta-galactosidase (RELION官方教程)
**来源**: EMPIAR-10204 / Zenodo

---

## 1. 背景：从SPA到cryo-ET的延伸

李赛课题组长期致力于原位结构生物学研究，利用冷冻电子断层成像（cryo-ET）揭示细胞内的分子机器结构和功能[page:5]。cryo-ET通过倾转序列（tilt-series）采集数据，重构三维断层图像（tomogram），并通过子断层平均（STA）获得高分辨率原位结构[page:0]。

本次demo虽基于单颗粒分析（SPA）方法，但涵盖的计算模块与cryo-ET存在明确对应关系：

| SPA模块 | cryo-ET对应模块 | 功能说明 |
|---------|----------------|----------|
| Motion correction | Motion correction（tilt-series） | 校正样品漂移/辐射损伤 |
| CTF estimation | CTF estimation（per-tilt） | 估计成像系统光学特性 |
| Particle picking | 子体积提取 | 识别/提取信号单元 |
| 2D/3D classification | 子断层分类 | 去除异常/构象分类 |
| 3D refinement | 子断层平均 | 高分辨率三维重构 |

**关键差异**：cryo-ET需处理倾转序列的对齐（tilt-series alignment）和断层重构（tomogram reconstruction），而SPA假设颗粒方向随机分布。两者的核心思想——通过多幅投影图的迭代对齐和平均来提升信噪比——是一致的。

---

## 2. 方法

### 2.1 数据集
- **样品**: beta-galactosidase（大肠杆菌β-半乳糖苷酶）
- **像素大小**: 1.06 Å
- **加速电压**: 300 kV
- **球差系数**: 2.7 mm
- **数据量**: [填写实际处理的micrographs数量] 幅，[填写实际处理的particles数量] 个颗粒

### 2.2 计算流程
本次demo在Ubuntu [填写版本] 系统上使用RELION [填写版本] 完成。硬件配置：[CPU核心数]核CPU，[内存大小]GB内存，[GPU型号，如有]。

**执行的步骤**（请根据实际运行情况勾选）：
- [x] CTF估计（使用GPU加速 / CPU模式）
- [x] 2D分类（10个类别，25轮迭代）
- [ ] 3D精修（如有）
- [ ] CTF精修（如有）
- [ ] Bayes polishing（如有）

**未执行步骤**（说明原因）：
- 完整数据集处理（受计算资源限制，使用子集+预计算结果）
- 原始数据motion correction（使用教程提供的已校正数据）
- 高级精修（受时间/GPU限制）

### 2.3 软件环境
- RELION版本：[填写版本号]
- GPU驱动：[填写CUDA/cuDNN版本，如使用]
- 其他依赖：[填写MPI库等]

---

## 3. 结果

### 3.1 CTF估计
**图1：CTF估计结果** [插入CTF质量图截图]

- 处理的micrographs数量：[填写数字]
- Defocus范围：[填写最小值] - [填写最大值] Å
- CTF拟合质量：[优秀/良好/一般，根据实际图像判断]

**说明**: CTF估计成功识别了显微图像的离焦范围，为后续颗粒提取和对齐提供参数。

---

### 3.2 2D分类
**图2：2D类别平均结果** [插入2D类别图截图]

- 类别数量：10
- 迭代轮次：25
- 颗粒总数：[填写数字]

**说明**: 2D类别平均展示了beta-galactosidase的不同投影角度，可识别出四聚体的典型对称性特征。类别清晰度表明数据质量和初始对齐效果良好。

---

### 3.3 3D精修（如有）
**图3：三维重构图** [插入3D map截图]

- 最终分辨率：[填写数字] Å
- 对称性：C1
- 重构方法：RELION 3D auto-refine

**图4：FSC曲线** [插入FSC曲线截图]

**说明**: FSC曲线在[填写分辨率] Å处达到0.143阈值，表明重构质量可靠。结构细节与已知的beta-galactosidase结构一致。

---

### 3.4 计算效率统计
| 步骤 | 运行时间 | GPU利用率 | 备注 |
|------|----------|-----------|------|
| CTF估计 | [填写时间] | [填写百分比] | [子集/完整数据] |
| 2D分类 | [填写时间] | [填写百分比] | [批次大小等参数] |
| 3D精修 | [填写时间] | [填写百分比] | [如有] |

---

## 4. 局限性与下一步

### 4.1 本次demo的局限
1. **数据量**: 受计算资源限制，仅处理了[填写数量]个micrographs/particles，完整数据集需更多时间
2. **流程完整性**: 依赖部分预计算结果，未完整跑完所有精修步骤
3. **GPU依赖**: 在无GPU环境下，部分步骤无法实际运行，仅展示结果
4. **手动验证**: 可视化截图依赖RELION GUI手动操作，缺乏完全自动化

### 4.2 与cryo-ET的扩展方向
虽然本次demo基于SPA，但为cryo-ET分析打下了基础。下一步可探索：

1. **Tilt-series处理**:
   - 使用IMOD或RELION的tilt-series alignment模块
   - 学习tomogram重构（加权反投影、SIRT等算法）

2. **子断层平均（STA）**:
   - 使用 Dynamo、EMAN2 或RELION的STA功能
   - 对比STA与SPA的分辨率/信噪比特性

3. **原位环境分析**:
   - 将STA结果与细胞环境关联（膜定位、细胞器相互作用等）
   - 结合李赛组的原位结构生物学研究[page:5]

4. **工作流优化**:
   - 使用Scipion集成cryo-ET全流程
   - 探索深度学习工具（如crYOLO的tilt-series版本）

### 4.3 可复现性说明
所有脚本、配置文件和结果已归档至：
- 主脚本：`run.sh`, `env.sh`, `collect_results.sh`
- 环境文件：`environment.yml`
- 结果目录：`results_bundle/`（含CTF/2D/3D结果和日志）

在满足硬件/软件要求的前提下，该demo可在1-2天内完全复现。

---

## 5. 参考资料

1. RELION官方教程：https://relion.readthedocs.io/
2. EMPIAR-10204数据集：https://www.ebi.ac.uk/pdbe/emdb/empiar/entry/10204/
3. Kimanius et al., "RELION-4.0 and 5.0", eLife (2021/2023)
4. 李赛课题组研究方向介绍 [page:5]
5. cryo-ET基础概念 [page:0]

---

**报告结束**

**附录：安装与运行指南**
```bash
# 1. 环境检查
bash env.sh

# 2. 安装依赖（如需要）
conda env create -f environment.yml
conda activate relion-demo

# 3. 运行demo
./run.sh all

# 4. 汇总结果
./collect_results.sh
```
