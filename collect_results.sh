#!/bin/bash
# Results Collector
# 用途：汇总关键结果到results_bundle目录

set -e

export WORKDIR=$(pwd)
export PROJECT=${WORKDIR}/project
export RESULTS=${WORKDIR}/results_bundle

mkdir -p ${RESULTS}/{ctf_estimation,2d_classification,3d_refinement,logs}

echo "Collecting results..."

# 1. CTF估计结果
echo "[1/5] Collecting CTF results..."
if [ -f "${PROJECT}/CTF/micrographs_ctf.star" ]; then
    cp ${PROJECT}/CTF/micrographs_ctf.star ${RESULTS}/ctf_estimation/

    # 提取CTF统计信息
    cat > ${RESULTS}/ctf_estimation/summary.txt << EOF
CTF Estimation Summary
Generated: $(date)

Total micrographs: $(grep "^ " ${PROJECT}/CTF/micrographs_ctf.star | wc -l)

Defocus range:
EOF
    grep "rlnDefocusU" ${PROJECT}/CTF/micrographs_ctf.star | \
        awk '{print $2}' | sort -n | \
        awk 'NR==1{min=$1; max=$1} {if($1<min) min=$1; if($1>max) max=$1} END{print "  Min: " min " Å\n  Max: " max " Å"}' \
        >> ${RESULTS}/ctf_estimation/summary.txt

    echo "✓ CTF results collected"
else
    echo "⚠ CTF results not found"
fi

# 2. 2D分类结果
echo "[2/5] Collecting 2D classification results..."
if [ -f "${PROJECT}/Class2D/run_it025_classes.mrcs" ]; then
    cp ${PROJECT}/Class2D/run_it025_classes.mrcs ${RESULTS}/2d_classification/
    cp ${PROJECT}/Class2D/run_it025_data.star ${RESULTS}/2d_classification/

    # 提取类别信息
    cat > ${RESULTS}/2d_classification/summary.txt << EOF
2D Classification Summary
Generated: $(date)

Number of classes: $(grep "rlnNumberOfClasses" ${PROJECT}/Class2D/run_it025_data.star | head -1 | awk '{print $2}')
Total particles: $(grep "^ " ${PROJECT}/Class2D/run_it025_data.star | wc -l)
EOF

    echo "✓ 2D classification results collected"
else
    echo "⚠ 2D classification results not found"
fi

# 3. 3D精修结果
echo "[3/5] Collecting 3D refinement results..."
if [ -f "${PROJECT}/Refine3D/run_it150_class001.mrc" ]; then
    cp ${PROJECT}/Refine3D/run_it150_class001.mrc ${RESULTS}/3d_refinement/
    cp ${PROJECT}/Refine3D/run_it150_data.star ${RESULTS}/3d_refinement/

    # 提取分辨率信息
    cat > ${RESULTS}/3d_refinement/summary.txt << EOF
3D Refinement Summary
Generated: $(date)

Resolution: $(grep "rlnEstimatedResolution" ${PROJECT}/Refine3D/run_it150_data.star | head -1 | awk '{print $2 " Å"}')
EOF

    echo "✓ 3D refinement results collected"
else
    echo "⚠ 3D refinement results not found"
fi

# 4. 日志文件
echo "[4/5] Collecting log files..."
if ls ${RESULTS}/logs/run_*.log 1> /dev/null 2>&1; then
    echo "✓ Log files exist"
else
    echo "⚠ No log files found"
fi

# 5. 生成元信息
echo "[5/5] Generating metadata..."
cat > ${RESULTS}/metadata.txt << EOF
# RELION Demo Metadata
Generated: $(date)
Dataset: beta-galactosidase (RELION tutorial)
Source: EMPIAR-10204 / Zenodo

## Data Statistics
EOF

if [ -d "${WORKDIR}/data/Micrographs" ]; then
    MICR_COUNT=$(ls ${WORKDIR}/data/Micrographs/*.mrc 2>/dev/null | wc -l)
    echo "Micrographs: ${MICR_COUNT}" >> ${RESULTS}/metadata.txt
fi

if [ -f "${WORKDIR}/data/Tutorial/results/particles.star" ]; then
    PART_COUNT=$(grep "^ " ${WORKDIR}/data/Tutorial/results/particles.star 2>/dev/null | wc -l)
    echo "Particles: ${PART_COUNT}" >> ${RESULTS}/metadata.txt
fi

cat >> ${RESULTS}/metadata.txt << EOF

## Processing Parameters
Pixel size: 1.06 Å
Voltage: 300 kV
Cs: 2.7 mm
Particle diameter: 340 Å
Symmetry: C1

## Steps Executed
EOF

if [ -f "${PROJECT}/CTF/micrographs_ctf.star" ]; then
    echo "✓ CTF estimation" >> ${RESULTS}/metadata.txt
fi
if [ -f "${PROJECT}/Class2D/run_it025_data.star" ]; then
    echo "✓ 2D classification" >> ${RESULTS}/metadata.txt
fi
if [ -f "${PROJECT}/Refine3D/run_it150_data.star" ]; then
    echo "✓ 3D refinement" >> ${RESULTS}/metadata.txt
fi

echo "✓ Metadata generated"

# 6. 生成清单
echo ""
echo "======================================"
echo "Results Summary"
echo "======================================"
cat ${RESULTS}/metadata.txt

echo ""
echo "Results collected in: ${RESULTS}"
echo "Directory structure:"
ls -R ${RESULTS}

echo ""
echo "Next steps:"
echo "1. Review results in ${RESULTS}"
echo "2. Generate report: fill in report_template.md with actual results"
echo "3. Create visualizations using RELION GUI"
