# bg-remover 环境自动修复脚本 (Windows)
# PowerShell 版本

# 颜色输出函数
function Print-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Print-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Print-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Print-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# 检查 Python 版本
function Test-Python {
    Print-Info "检查 Python 版本..."

    try {
        $pythonCmd = Get-Command python -ErrorAction SilentlyContinue
        if ($null -eq $pythonCmd) {
            $pythonCmd = Get-Command py -ErrorAction SilentlyContinue
        }

        if ($null -ne $pythonCmd) {
            $versionOutput = & python --version 2>&1
            if ($versionOutput -match "Python (\d+)\.(\d+)\.(\d+)") {
                $major = [int]$matches[1]
                $minor = [int]$matches[2]

                Print-Success "找到 Python $versionOutput"

                if ($major -lt 3 -or ($major -eq 3 -and $minor -lt 8)) {
                    Print-Error "Python 版本过低，需要 Python 3.8 或更高版本"
                    Print-Info "请升级 Python: https://www.python.org/downloads/"
                    return $false
                }

                return $true
            }
        }

        Print-Error "未找到 Python 3"
        Print-Info "请安装 Python 3.8+: https://www.python.org/downloads/"
        return $false
    }
    catch {
        Print-Error "检查 Python 时出错: $_"
        return $false
    }
}

# 检查 pip
function Test-Pip {
    Print-Info "检查 pip..."

    try {
        $pipTest = & python -m pip --version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Print-Success "pip 已安装"
            return $true
        }
    }
    catch {
        # 继续尝试安装
    }

    Print-Warning "pip 未安装，正在安装..."
    try {
        & python -m ensurepip --upgrade
        Print-Success "pip 安装成功"
        return $true
    }
    catch {
        Print-Error "pip 安装失败"
        return $false
    }
}

# 检查 rembg
function Test-Rembg {
    Print-Info "检查 rembg..."

    try {
        $testResult = & python -c "import rembg; print(rembg.__version__)" 2>&1
        if ($LASTEXITCODE -eq 0) {
            Print-Success "rembg 已安装 (版本: $testResult)"
            return $true
        }
    }
    catch {
        # rembg 未安装
    }

    Print-Warning "rembg 未安装"
    return $false
}

# 安装 rembg
function Install-Rembg {
    Print-Info "正在安装 rembg..."
    Print-Warning "这可能需要几分钟时间，请耐心等待..."

    try {
        & python -m pip install rembg
        if ($LASTEXITCODE -eq 0) {
            Print-Success "rembg 安装成功！"
            return $true
        }
    }
    catch {
        Print-Error "rembg 安装失败"
    }

    return $false
}

# 测试 rembg 功能
function Test-RembgFunction {
    Print-Info "测试 rembg 功能..."

    try {
        $testResult = & python -c "from rembg import remove; print('OK')" 2>&1
        if ($testResult -match "OK") {
            Print-Success "rembg 功能测试通过！"
            return $true
        }
        else {
            Print-Error "rembg 功能测试失败: $testResult"
            return $false
        }
    }
    catch {
        Print-Error "rembg 功能测试失败: $_"
        return $false
    }
}

# 显示使用说明
function Show-Usage {
    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host "  bg-remover 环境修复完成！" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "使用方法："
    Write-Host ""
    Write-Host "  命令行："
    Write-Host "    rembg i input.jpg output.png" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  Python 代码："
    Write-Host "    from rembg import remove" -ForegroundColor Yellow
    Write-Host "    with open('input.jpg', 'rb') as f:" -ForegroundColor Yellow
    Write-Host "        output = remove(f.read())" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  Claude Code Skill："
    Write-Host "    /bg-remover 抠图" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Cyan
}

# 主函数
function Main {
    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host "  bg-remover 环境自动修复工具" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Cyan
    Write-Host ""

    # 检查 Python
    if (-not (Test-Python)) {
        Print-Error "环境检查失败：Python 不符合要求"
        exit 1
    }

    Write-Host ""

    # 检查 pip
    if (-not (Test-Pip)) {
        Print-Error "环境检查失败：pip 不可用"
        exit 1
    }

    Write-Host ""

    # 检查并安装 rembg
    if (-not (Test-Rembg)) {
        Write-Host ""
        if (Install-Rembg) {
            Write-Host ""
            Test-RembgFunction
            Show-Usage
        }
        else {
            Print-Error "rembg 安装失败，请手动安装"
            Print-Info "运行: python -m pip install rembg"
            exit 1
        }
    }
    else {
        Write-Host ""
        Test-RembgFunction
        Show-Usage
    }
}

# 运行主函数
Main
