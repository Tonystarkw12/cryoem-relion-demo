# RELION单颗粒分析Demo

基于RELION 5.0官方教程的冷冻电镜单颗粒分析（SPA）演示项目，使用beta-galactosidase数据集完成从CTF估计到3D精修的核心流程。

## 项目概述

本项目旨在为cryo-ET研究提供一个可快速上手的SPA基础训练，涵盖以下核心模块：
- CTF估计（CTF Estimation）
- 2D分类（2D Classification）
- 3D精修（3D Refinement）

**与cryo-ET的关联**：虽然本demo基于SPA方法，但其计算模块与cryo-ET存在明确对应关系（如motion correction、CTF correction、分类和重构思想），为后续学习tilt-series处理和子断层平均（STA）打下基础。

## 快速开始

### 1. 环境检查

首先检查系统环境是否满足要求：

```bash
bash env.sh
```

该脚本会自动检测：
- 操作系统和硬件（CPU、内存、GPU）
- 磁盘空间
- 软件依赖（RELION、MPI等）
- 网络连接

### 2. 一键运行

完成环境检查后，运行以下命令执行完整流程：

```bash
bash run.sh all
```

该命令会自动：
- 下载数据（约22GB，包含完整数据和预计算结果）
- 运行/验证CTF估计
- 运行/验证2D分类
- 运行/验证3D精修
- 汇总结果

### 3. 分步运行

如需分步执行或单独运行某个步骤：

```bash
# 仅下载数据
bash run.sh download

# 仅运行CTF估计
bash run.sh ctf

# 仅运行2D分类
bash run.sh class2d

# 仅运行3D精修
bash run.sh refine3d

# 汇总结果
bash run.sh results
```

### 4. 查看结果

结果会自动汇总到 `results_bundle/` 目录：

```bash
ls -R results_bundle/
```

关键文件：
- `results_bundle/metadata.txt` - 数据集元信息
- `results_bundle/ctf_estimation/` - CTF估计结果
- `results_bundle/2d_classification/` - 2D分类结果
- `results_bundle/3d_refinement/` - 3D精修结果

## 目录结构

```
.
├── data/                   # 数据目录（自动下载）
│   ├── Movies/            # 原始电影数据
│   ├── Micrographs/       # 运动校正后的显微图像
│   └── Tutorial/          # RELION教程项目（含预计算结果）
├── project/               # RELION工作目录
│   ├── CTF/              # CTF估计结果
│   ├── Class2D/          # 2D分类结果
│   └── Refine3D/         # 3D精修结果
├── results_bundle/       # 结果汇总目录
│   ├── ctf_estimation/
│   ├── 2d_classification/
│   ├── 3d_refinement/
│   ├── logs/
│   └── metadata.txt
├── env.sh                # 环境检查脚本
├── run.sh                # 主执行脚本
├── collect_results.sh    # 结果汇总脚本
├── environment.yml       # Conda环境配置
├── README.md             # 项目说明（本文件）
└── report_template.md    # 报告模板
```

## 环境要求

### 硬件要求
- **CPU**: 8核以上推荐（最低4核）
- **内存**: 32GB以上推荐（最低16GB）
- **GPU**: NVIDIA GPU（CUDA支持），可选但强烈推荐
- **存储**: 50GB可用空间（完整数据）或 10GB（仅预计算结果）

### 软件要求
- **操作系统**: Ubuntu 20.04/22.04 或兼容Linux发行版
- **RELION**: 5.0+ 或 4.0+
- **MPI**: OpenMPI或MPICH
- **Python**: 3.8+（可选，用于可视化）

## 安装RELION

### 方案A：使用Conda（推荐）

```bash
# 创建环境
conda env create -f environment.yml
conda activate relion-demo
```

### 方案B：使用Module系统（HPC集群）

```bash
module load relion/5.0
```

### 方案C：从源码编译

参考RELION官方文档：https://github.com/3dem/relion

## 数据集信息

- **样品**: beta-galactosidase（大肠杆菌β-半乳糖苷酶）
- **像素大小**: 1.06 Å
- **加速电压**: 300 kV
- **球差系数**: 2.7 mm
- **来源**: EMPIAR-10204 / RELION官方教程
- **下载地址**: https://zenodo.org/record/5336386

## 常见问题

### Q1: RELION未找到
**A**: 运行 `bash env.sh` 检查RELION是否安装。如未安装，参考上述"安装RELION"部分。

### Q2: GPU检测失败
**A**: 检查NVIDIA驱动：
```bash
nvidia-smi
```
如无GPU，脚本会自动切换到CPU模式（速度较慢）。

### Q3: 磁盘空间不足
**A**: 可以修改 `run.sh` 中的 `NUM_MICROGRAPHS` 和 `NUM_PARTICLES` 变量，仅处理数据子集。

### Q4: 数据下载失败
**A**: 检查网络连接，或手动下载：
```bash
cd data/
wget https://zenodo.org/record/5336386/files/tutorial_results.tar
wget https://zenodo.org/record/5336386/files/tutorial_data.tar
tar -xf tutorial_results.tar
tar -xf tutorial_data.tar
```

### Q5: 运行时间过长
**A**:
- 使用预计算结果（脚本默认）
- 仅运行关键步骤（如仅CTF估计）
- 减少数据量（修改 `run.sh` 中的子集大小）

## 输出结果

完成所有步骤后，将得到：

1. **CTF估计结果**: 显微图像的离焦参数和CTF拟合质量
2. **2D分类结果**: beta-galactosidase的不同投影角度
3. **3D精修结果**: 高分辨率三维重构图和FSC曲线
4. **技术报告**: 使用 `report_template.md` 填写实际结果

## 从SPA到cryo-ET

本demo为cryo-ET研究提供了基础训练。下一步可学习：

1. **Tilt-series处理**: IMOD或RELION的tilt-series alignment
2. **Tomogram重构**: 加权反投影、SIRT等算法
3. **子断层平均（STA）**: Dynamo、EMAN2或RELION的STA功能
4. **原位结构分析**: 结合细胞环境的原位结构生物学

## 参考资源

- [RELION官方文档](https://relion.readthedocs.io/)
- [RELION教程](https://relion.readthedocs.io/en/release-5.0/tutorial.html)
- [EMPIAR-10204数据集](https://www.ebi.ac.uk/pdbe/emdb/empiar/entry/10204/)
- [cryo-ET基础概念](https://en.wikipedia.org/wiki/Cryo-electron_tomography)

## 许可证

本项目遵循RELION的许可证（GNU GPLv2或更高版本）。

## 联系方式

如有问题或建议，请提交Issue或Pull Request。

---

**最后更新**: 2025-12-30
