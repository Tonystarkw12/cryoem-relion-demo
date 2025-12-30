#!/bin/bash
# RELION Demo Runner
# 用途：断点续跑、参数化配置、日志记录
# 使用：./run.sh [step]
#   step: all | ctf | class2d | refine3d | results

set -e  # 遇到错误立即退出
set -u  # 未定义变量报错

# ==================== 配置区 ====================
export WORKDIR=$(pwd)
export DATA=${WORKDIR}/data
export PROJECT=${WORKDIR}/project
export RESULTS=${WORKDIR}/results_bundle
export LOGFILE=${RESULTS}/logs/run_$(date +%Y%m%d_%H%M%S).log

# 数据子集大小（用于快速测试）
export NUM_MICROGRAPHS=10  # 完整数据集改为 -1
export NUM_PARTICLES=1000   # 完整数据集改为 -1

# GPU使用（0=禁用，1=启用，-1=自动检测）
export USE_GPU=-1

# 预计算结果路径
export PRECOMPUTED=${DATA}/Tutorial/results
# =================================================

mkdir -p ${RESULTS}/logs

log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*" | tee -a ${LOGFILE}
}

check_step() {
    local step=$1
    local checkfile=$2
    if [ -f "$checkfile" ]; then
        log "✓ Step '$step' already completed (found $checkfile)"
        return 0
    else
        return 1
    fi
}

# 检测GPU
detect_gpu() {
    if [ $USE_GPU -eq -1 ]; then
        if command -v nvidia-smi &> /dev/null; then
            log "GPU detected, enabling GPU acceleration"
            export USE_GPU=1
        else
            log "No GPU detected, using CPU-only mode"
            export USE_GPU=0
        fi
    fi
}

# 步骤0：数据下载
download_data() {
    log "Starting data download..."

    if [ -f "${DATA}/tutorial_results.tar" ] || [ -d "${PRECOMPUTED}" ]; then
        log "✓ Data already downloaded"
        return 0
    fi

    log "Downloading RELION tutorial data from Zenodo..."
    cd ${DATA}

    # 下载预计算结果（必需，较小）
    log "Downloading precomputed results (~2GB)..."
    wget -c https://zenodo.org/record/5336386/files/tutorial_results.tar

    # 可选：下载完整数据（如果需要从头运行）
    log "Downloading full dataset (~20GB)..."
    wget -c https://zenodo.org/record/5336386/files/tutorial_data.tar

    log "Extracting archives..."
    tar -xf tutorial_results.tar
    tar -xf tutorial_data.tar

    log "✓ Data download completed"
}

# 步骤1：CTF估计
run_ctf() {
    log "Starting CTF estimation..."

    if check_step "CTF" "${PROJECT}/CTF/micrographs_ctf.star"; then
        return 0
    fi

    detect_gpu
    cd ${PROJECT}
    mkdir -p CTF

    # 优先使用预计算结果
    if [ -f "${PRECOMPUTED}/micrographs_ctf.star" ]; then
        log "Using precomputed CTF results"
        cp ${PRECOMPUTED}/micrographs_ctf.star ${PROJECT}/CTF/
    else
        log "Running CTF estimation from scratch..."
        local micrograph_list=$(ls ${DATA}/Micrographs/*.mrc 2>/dev/null | head -${NUM_MICROGRAPHS})

        if [ -z "$micrograph_list" ]; then
            log "✗ No micrographs found in ${DATA}/Micrographs/"
            log "Please download data first using: ./run.sh download"
            return 1
        fi

        if [ $USE_GPU -eq 1 ]; then
            relion_run_ctffind \
                --i $micrograph_list \
                --o CTF/ \
                --gpu \
                --angpix 1.06 --Cs 2.7 --kV 300 \
                --BoxSize 256 --MinDefocus 5000 --MaxDefocus 30000 \
                | tee -a ${LOGFILE}
        else
            relion_run_ctffind \
                --i $micrograph_list \
                --o CTF/ \
                --angpix 1.06 --Cs 2.7 --kV 300 \
                --BoxSize 256 --MinDefocus 5000 --MaxDefocus 30000 \
                | tee -a ${LOGFILE}
        fi
    fi

    log "✓ CTF estimation completed"
}

# 步骤2：2D分类
run_class2d() {
    log "Starting 2D classification..."

    if check_step "2D Class" "${PROJECT}/Class2D/run_it025_data.star"; then
        return 0
    fi

    detect_gpu
    cd ${PROJECT}
    mkdir -p Class2D

    if [ -f "${PRECOMPUTED}/run_it025_data.star" ]; then
        log "Using precomputed 2D classification results"
        cp ${PRECOMPUTED}/run_it025_data.star ${PROJECT}/Class2D/
        cp ${PRECOMPUTED}/run_it025_classes.mrcs ${PROJECT}/Class2D/
    else
        log "Running 2D classification from scratch..."
        # 需要particle文件，实际使用时需要先做particle picking
        if [ ! -f "${PRECOMPUTED}/particles.star" ]; then
            log "✗ Particle file not found: ${PRECOMPUTED}/particles.star"
            return 1
        fi

        relion_run_class2d \
            --i ${PRECOMPUTED}/particles.star \
            --o Class2D/ \
            $( [ $USE_GPU -eq 1 ] && echo "--gpu" ) \
            --nr_classes 10 --particle_diameter 340 \
            --angpix 1.06 --nr_iter 25 \
            | tee -a ${LOGFILE}
    fi

    log "✓ 2D classification completed"
}

# 步骤3：3D精修
run_refine3d() {
    log "Starting 3D refinement..."

    if check_step "3D Refine" "${PROJECT}/Refine3D/run_it150_data.star"; then
        return 0
    fi

    detect_gpu
    cd ${PROJECT}
    mkdir -p Refine3D

    if [ -f "${PRECOMPUTED}/run_it150_data.star" ]; then
        log "Using precomputed 3D refinement results"
        cp ${PRECOMPUTED}/run_it150_data.star ${PROJECT}/Refine3D/
        cp ${PRECOMPUTED}/run_it150_class001.mrc ${PROJECT}/Refine3D/
    else
        log "Running 3D refinement from scratch..."
        # 完整流程需要先做初始模型生成
        if [ ! -f "${PRECOMPUTED}/particles.star" ]; then
            log "✗ Particle file not found: ${PRECOMPUTED}/particles.star"
            return 1
        fi

        relion_run_refine \
            --i ${PRECOMPUTED}/particles.star \
            --o Refine3D/ \
            $( [ $USE_GPU -eq 1 ] && echo "--gpu" ) \
            --angpix 1.06 --particle_diameter 340 \
            --sym C1 --nr_iter 25 \
            | tee -a ${LOGFILE}
    fi

    log "✓ 3D refinement completed"
}

# 步骤4：结果汇总
run_collect() {
    log "Collecting results..."
    bash collect_results.sh
    log "✓ Results collected"
}

# 主流程
main() {
    local step=${1:-all}

    log "RELION Demo started"
    log "Configuration: WORKDIR=${WORKDIR}, USE_GPU=${USE_GPU}"
    log "Step: ${step}"

    case $step in
        download)
            download_data
            ;;
        ctf)
            run_ctf
            ;;
        class2d)
            run_class2d
            ;;
        refine3d)
            run_refine3d
            ;;
        results)
            run_collect
            ;;
        all)
            download_data
            run_ctf
            run_class2d
            run_refine3d
            run_collect
            ;;
        *)
            echo "Usage: $0 [all|download|ctf|class2d|refine3d|results]"
            exit 1
            ;;
    esac

    log "RELION Demo completed successfully"
}

main "$@"
