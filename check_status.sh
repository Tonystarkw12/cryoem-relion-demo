#!/bin/bash
# 快速状态检查脚本

echo "======================================"
echo "RELION Demo 状态检查"
echo "======================================"
echo ""

# 1. 检查数据下载
echo "[1/5] 数据下载状态..."
if [ -f "data/tutorial_results.tar" ]; then
    SIZE=$(du -h data/tutorial_results.tar | awk '{print $1}')
    echo "✓ 预计算结果已下载: ${SIZE}"
else
    echo "⏳ 预计算结果下载中..."
fi

if [ -f "data/tutorial_data.tar" ]; then
    SIZE=$(du -h data/tutorial_data.tar | awk '{print $1}')
    echo "✓ 完整数据集已下载: ${SIZE}"
else
    echo "⏳ 完整数据集下载中或未开始"
fi

# 2. 检查数据解压
echo ""
echo "[2/5] 数据解压状态..."
if [ -d "data/Tutorial/results" ]; then
    echo "✓ 预计算结果已解压"
else
    echo "⏳ 预计算结果未解压或解压中"
fi

if [ -d "data/Micrographs" ]; then
    MICR_COUNT=$(ls data/Micrographs/*.mrc 2>/dev/null | wc -l)
    echo "✓ 完整数据集已解压: ${MICR_COUNT} 幅显微图像"
else
    echo "⏳ 完整数据集未解压"
fi

# 3. 检查conda环境
echo ""
echo "[3/5] Conda环境状态..."
if conda env list | grep -q "relion-demo"; then
    echo "✓ Conda环境 'relion-demo' 已创建"
else
    echo "⏳ Conda环境创建中..."
fi

# 4. 检查RELION安装
echo ""
echo "[4/5] RELION安装状态..."
if conda run -n relion-demo -- relion --version &> /dev/null; then
    VERSION=$(conda run -n relion-demo -- relion --version 2>&1 | head -1)
    echo "✓ RELION已安装: ${VERSION}"
else
    echo "⏳ RELION安装中或未安装"
fi

# 5. 检查结果
echo ""
echo "[5/5] 结果文件状态..."
if [ -f "results_bundle/metadata.txt" ]; then
    echo "✓ 结果已生成"
    echo ""
    echo "结果摘要:"
    cat results_bundle/metadata.txt
else
    echo "⏳ 结果未生成（需要先运行 ./run.sh）"
fi

echo ""
echo "======================================"
echo "后台任务"
echo "======================================"
echo "数据下载和RELION安装正在后台进行中"
echo "查看日志: tail -f conda_install.log"
echo "查看下载: ls -lh data/*.tar"
echo ""
