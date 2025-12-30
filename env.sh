#!/bin/bash
# RELION Environment Checker
# 用途：检测软件、硬件、依赖是否满足要求

echo "======================================"
echo "RELION Demo Environment Check"
echo "======================================"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查函数
check_pass() {
    echo -e "${GREEN}✓${NC} $1"
}

check_fail() {
    echo -e "${RED}✗${NC} $1"
}

check_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# 1. 操作系统
echo "=== 1. Operating System ==="
if [ -f /etc/os-release ]; then
    . /etc/os-release
    check_pass "OS: $NAME"
else
    check_warn "Cannot detect OS version"
fi

# 2. CPU
echo ""
echo "=== 2. Hardware ==="
CPU_CORES=$(nproc)
if [ $CPU_CORES -ge 8 ]; then
    check_pass "CPU cores: $CPU_CORES (recommended: ≥8)"
elif [ $CPU_CORES -ge 4 ]; then
    check_warn "CPU cores: $CPU_CORES (minimum: 4, may be slow)"
else
    check_fail "CPU cores: $CPU_CORES (insufficient, minimum: 4)"
fi

# 内存
MEM_GB=$(free -g | awk '/^Mem:/{print $2}')
if [ $MEM_GB -ge 32 ]; then
    check_pass "Memory: ${MEM_GB}GB (recommended: ≥32GB)"
elif [ $MEM_GB -ge 16 ]; then
    check_warn "Memory: ${MEM_GB}GB (minimum: 16GB)"
else
    check_fail "Memory: ${MEM_GB}GB (insufficient, minimum: 16GB)"
fi

# GPU
if command -v nvidia-smi &> /dev/null; then
    GPU_NAME=$(nvidia-smi --query-gpu=name --format=csv,noheader | head -1)
    GPU_MEM=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader | head -1)
    check_pass "GPU: $GPU_NAME ($GPU_MEM)"
else
    check_warn "No GPU detected. CPU-only mode will be used."
fi

# 3. 磁盘空间
echo ""
echo "=== 3. Disk Space ==="
AVAIL_GB=$(df -BG . | tail -1 | awk '{print $4}' | tr -d 'G')
if [ $AVAIL_GB -ge 50 ]; then
    check_pass "Available space: ${AVAIL_GB}GB (sufficient for full dataset)"
elif [ $AVAIL_GB -ge 10 ]; then
    check_warn "Available space: ${AVAIL_GB}GB (enough for subset + precomputed results)"
else
    check_fail "Available space: ${AVAIL_GB}GB (insufficient, minimum: 10GB)"
fi

# 4. 软件依赖
echo ""
echo "=== 4. Software Dependencies ==="

# RELION
if command -v relion &> /dev/null; then
    RELION_VER=$(relion --version 2>&1 | head -1 || echo "unknown version")
    check_pass "RELION: $RELION_VER"

    # 检查版本
    if [[ $RELION_VER =~ ([0-9]\.[0-9]) ]]; then
        VER_NUM=${BASH_REMATCH[1]}
        if (( $(echo "$VER_NUM >= 4.0" | bc -l) )); then
            check_pass "RELION version ≥4.0 (current: $VER_NUM)"
        else
            check_warn "RELION version <4.0 (current: $VER_NUM), may have compatibility issues"
        fi
    fi
else
    check_fail "RELION not found. Please install or load module."
    echo "    Installation options:"
    echo "    - Module: module load relion/5.0"
    echo "    - Conda: conda install -c conda-forge relion"
    echo "    - Compile: https://github.com/3dem/relion"
fi

# MPI
if command -v mpirun &> /dev/null; then
    MPI_VER=$(mpirun --version 2>&1 | head -1)
    check_pass "MPI: $MPI_VER"
else
    check_warn "MPI not found. RELION may still work in single-threaded mode."
fi

# Python（可选）
if command -v python3 &> /dev/null; then
    PY_VER=$(python3 --version)
    check_pass "Python: $PY_VER (optional, for visualization)"
else
    check_warn "Python3 not found. Optional visualization scripts may not work."
fi

# 5. 网络连接
echo ""
echo "=== 5. Network Connectivity ==="
if wget -q --spider https://zenodo.org 2>/dev/null; then
    check_pass "Zenodo accessible (data download source)"
else
    check_fail "Zenodo not accessible. Check network or firewall."
fi

# 6. 权限检查
echo ""
echo "=== 6. Permissions ==="
if [ -w "." ]; then
    check_pass "Current directory writable"
else
    check_fail "Current directory not writable"
fi

if command -v sudo &> /dev/null; then
    check_pass "Sudo access available (for installation if needed)"
else
    check_warn "No sudo access. Installation may require manual intervention."
fi

# 7. 总结
echo ""
echo "======================================"
echo "Summary"
echo "======================================"

# 严重问题计数
CRITICAL_FAILS=0

if ! command -v relion &> /dev/null; then
    CRITICAL_FAILS=$((CRITICAL_FAILS + 1))
fi

if [ $MEM_GB -lt 16 ]; then
    CRITICAL_FAILS=$((CRITICAL_FAILS + 1))
fi

if [ $AVAIL_GB -lt 10 ]; then
    CRITICAL_FAILS=$((CRITICAL_FAILS + 1))
fi

if [ $CRITICAL_FAILS -eq 0 ]; then
    echo -e "${GREEN}All critical checks passed! Ready to run demo.${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Run: ./run.sh all"
    echo "2. Or run specific steps: ./run.sh ctf"
    exit 0
else
    echo -e "${RED}$CRITICAL_FAILS critical issue(s) found. Please resolve before running demo.${NC}"
    exit 1
fi
