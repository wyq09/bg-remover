#!/bin/bash
# bg-remover 环境自动修复脚本
# 支持 macOS 和 Linux

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查 Python 版本
check_python() {
    print_info "检查 Python 版本..."

    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version | awk '{print $2}')
        PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
        PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)

        print_success "找到 Python $PYTHON_VERSION"

        if [ "$PYTHON_MAJOR" -lt 3 ] || ([ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -lt 8 ]); then
            print_error "Python 版本过低，需要 Python 3.8 或更高版本"
            print_info "请升级 Python: https://www.python.org/downloads/"
            return 1
        fi

        return 0
    else
        print_error "未找到 Python 3"
        print_info "请安装 Python 3.8+: https://www.python.org/downloads/"
        return 1
    fi
}

# 检查 pip
check_pip() {
    print_info "检查 pip..."

    if command -v pip3 &> /dev/null; then
        print_success "pip3 已安装"
        PIP_CMD="pip3"
    elif command -v pip &> /dev/null; then
        print_success "pip 已安装"
        PIP_CMD="pip"
    else
        print_error "未找到 pip"
        print_info "正在安装 pip..."
        python3 -m ensurepip --upgrade
        PIP_CMD="pip3"
    fi

    return 0
}

# 检查并安装 rembg
check_rembg() {
    print_info "检查 rembg..."

    if python3 -c "import rembg" 2>/dev/null; then
        REMBG_VERSION=$(python3 -c "import rembg; print(rembg.__version__)" 2>/dev/null || echo "unknown")
        print_success "rembg 已安装 (版本: $REMBG_VERSION)"
        return 0
    else
        print_warning "rembg 未安装"
        return 1
    fi
}

# 安装 rembg
install_rembg() {
    print_info "正在安装 rembg..."
    print_warning "这可能需要几分钟时间，请耐心等待..."

    if $PIP_CMD install rembg; then
        print_success "rembg 安装成功！"
        return 0
    else
        print_error "rembg 安装失败"
        print_info "尝试使用 --user 参数安装..."
        if $PIP_CMD install --user rembg; then
            print_success "rembg 安装成功！"
            return 0
        fi
        return 1
    fi
}

# 检查系统资源
check_system() {
    print_info "检查系统资源..."

    # 检查磁盘空间
    if [[ "$OSTYPE" == "darwin"* ]]; then
        DISK_FREE=$(df -h . | tail -1 | awk '{print $4}' | sed 's/G//')
        if (( $(echo "$DISK_FREE < 1" | bc -l) )); then
            print_warning "磁盘空间不足 1GB，可能影响模型下载"
        else
            print_success "磁盘空间充足"
        fi
    fi

    # 检查内存 (仅 macOS)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        MEM_GB=$(sysctl hw.memsize | awk '{print $2/1024/1024/1024}')
        if (( $(echo "$MEM_GB < 4" | bc -l) )); then
            print_warning "内存少于 4GB，处理大图片可能会慢"
        else
            print_success "内存充足"
        fi
    fi
}

# 测试 rembg 功能
test_rembg() {
    print_info "测试 rembg 功能..."

    # 创建测试图片
    TEST_SCRIPT=$(cat << 'EOF'
import sys
try:
    from rembg import remove
    print("OK")
    sys.exit(0)
except Exception as e:
    print(f"ERROR: {e}")
    sys.exit(1)
EOF
)

    RESULT=$(python3 -c "$TEST_SCRIPT" 2>&1)

    if [[ "$RESULT" == *"OK"* ]]; then
        print_success "rembg 功能测试通过！"
        return 0
    else
        print_error "rembg 功能测试失败: $RESULT"
        return 1
    fi
}

# 显示使用说明
show_usage() {
    echo ""
    echo "=========================================="
    echo "  bg-remover 环境修复完成！"
    echo "=========================================="
    echo ""
    echo "使用方法："
    echo ""
    echo "  命令行："
    echo "    rembg i input.jpg output.png"
    echo ""
    echo "  Python 代码："
    echo "    from rembg import remove"
    echo "    with open('input.jpg', 'rb') as f:"
    echo "        output = remove(f.read())"
    echo ""
    echo "  Claude Code Skill："
    echo "    /bg-remover 抠图"
    echo ""
    echo "=========================================="
}

# 主函数
main() {
    echo ""
    echo "=========================================="
    echo "  bg-remover 环境自动修复工具"
    echo "=========================================="
    echo ""

    # 检查 Python
    if ! check_python; then
        print_error "环境检查失败：Python 不符合要求"
        exit 1
    fi

    echo ""

    # 检查 pip
    if ! check_pip; then
        print_error "环境检查失败：pip 不可用"
        exit 1
    fi

    echo ""

    # 检查系统资源
    check_system

    echo ""

    # 检查 rembg
    if ! check_rembg; then
        echo ""
        if install_rembg; then
            echo ""
            test_rembg
            show_usage
        else
            print_error "rembg 安装失败，请手动安装"
            print_info "运行: pip3 install rembg"
            exit 1
        fi
    else
        echo ""
        test_rembg
        show_usage
    fi
}

# 运行主函数
main
