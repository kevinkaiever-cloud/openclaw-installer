# OpenClaw Windows 一键安装程序
# 独立版本 - 可单独分发
# 用法: powershell -ExecutionPolicy Bypass -File OpenClaw-Setup.ps1

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoUrl = "https://github.com/kevinkaiever-cloud/openclaw.git"

$installDir = "$env:LOCALAPPDATA\OpenClaw"
$nodeVersion = "22.12.0"
$nodeMirror = "https://npmmirror.com/mirrors/node"
$gitMirror = "https://npmmirror.com/mirrors/git-for-windows"
$tempDir = "$env:TEMP\openclaw-setup"

function Write-Step { param($msg) Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Write-Ok { param($msg) Write-Host "  [OK] $msg" -ForegroundColor Green }
function Write-Warn { param($msg) Write-Host "  [!] $msg" -ForegroundColor Yellow }

Write-Host @"

  ___                  _    ____ _                 
 / _ \ _ __   ___ ___ | |  / ___| | __ _ _ __ ___  
| | | | '_ \ / __/ _ \| | | |   | |/ _  | '__/ _ \ 
| |_| | |_) | (_| (_) | | | |___| | (_| | | |  __/ 
 \___/| .__/ \___\___/|_|  \____|_|\__,_|_|  \___| 
      |_|   Windows 一键安装                      
"@ -ForegroundColor Magenta

function Ensure-Node {
    $nodeExe = Get-Command node -ErrorAction SilentlyContinue
    if ($nodeExe) {
        $v = & node -v 2>$null
        if ($v -match "v(\d+)\.(\d+)") {
            $major = [int]$Matches[1]
            if ($major -ge 22) {
                Write-Ok "Node.js 已安装: $v"
                return $true
            }
        }
    }
    Write-Step "安装 Node.js $nodeVersion..."
    $nodeMsi = "$tempDir\node-$nodeVersion-x64.msi"
    if (-not (Test-Path $nodeMsi)) {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        Invoke-WebRequest -Uri "$nodeMirror/v$nodeVersion/node-v$nodeVersion-x64.msi" `
            -OutFile $nodeMsi -UseBasicParsing
    }
    Start-Process msiexec.exe -ArgumentList "/i", "`"$nodeMsi`"", "/quiet", "ADDLOCAL=ALL" -Wait
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    if (Get-Command node -ErrorAction SilentlyContinue) {
        Write-Ok "Node.js 安装完成"
        return $true
    }
    Write-Warn "Node.js 安装可能未完成，请重启终端后重试"
    return $false
}

function Ensure-Git {
    if (Test-Path "C:\Program Files\Git\bin\bash.exe") {
        Write-Ok "Git 已安装"
        return $true
    }
    Write-Step "安装 Git..."
    $gitExe = "$tempDir\Git-installer.exe"
    if (-not (Test-Path $gitExe)) {
        $gitVersion = "2.47.1"
        $gitUrl = "$gitMirror/v$gitVersion.windows.1/Git-$gitVersion-64-bit.exe"
        Invoke-WebRequest -Uri $gitUrl -OutFile $gitExe -UseBasicParsing
    }
    Start-Process -FilePath $gitExe -ArgumentList "/VERYSILENT", "/NORESTART" -Wait
    if (Test-Path "C:\Program Files\Git\bin\bash.exe") {
        Write-Ok "Git 安装完成"
        return $true
    }
    Write-Warn "Git 未安装。若后续构建失败，请手动安装 Git for Windows"
    return $false
}

# 检查便携包
$portableZip = Get-ChildItem -Path $scriptDir -Filter "OpenClaw-Portable-win64-*.zip" -ErrorAction SilentlyContinue | Select-Object -First 1
$usePortable = $null -ne $portableZip

if ($usePortable) {
    Write-Step "检测到便携包: $($portableZip.Name)"
    Ensure-Node | Out-Null
    Ensure-Git | Out-Null

    Write-Step "解压到 $installDir"
    if (Test-Path $installDir) { Remove-Item $installDir -Recurse -Force }
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    Expand-Archive -Path $portableZip.FullName -DestinationPath $installDir -Force
    Write-Ok "解压完成"
} else {
    Write-Step "从 GitHub 克隆并构建..."
    if (-not (Ensure-Node)) { exit 1 }
    if (-not (Ensure-Git)) { exit 1 }

    $env:Path = "C:\Program Files\Git\bin;$env:Path"
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

    Write-Step "安装 pnpm"
    npm install -g pnpm 2>&1 | Out-Null

    $cloneDir = "$tempDir\openclaw-clone"
    if (Test-Path $cloneDir) { Remove-Item $cloneDir -Recurse -Force }

    Write-Step "克隆仓库: $repoUrl"
    git clone --depth 1 $repoUrl $cloneDir 2>&1 | Out-Null

    Write-Step "安装依赖 (约 1-2 分钟)..."
    Push-Location $cloneDir
    try {
        pnpm install --frozen-lockfile 2>&1 | Out-Null
        Write-Step "构建 UI..."
        pnpm ui:build 2>&1 | Out-Null
        Write-Step "构建项目..."
        pnpm build 2>&1 | Out-Null

        Write-Step "安装到 $installDir"
        if (Test-Path $installDir) { Remove-Item $installDir -Recurse -Force }
        Copy-Item $cloneDir $installDir -Recurse -Force
        Remove-Item "$installDir\.git" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Ok "构建完成"
    } finally {
        Pop-Location
        Remove-Item $cloneDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 创建启动脚本
$launcherContent = @"
@echo off
chcp 65001 >nul
cd /d "%~dp0"
set PATH=C:\Program Files\Git\bin;%PATH%
echo 正在启动 OpenClaw 网关...
echo 控制面板: http://127.0.0.1:18789
echo.
node openclaw.mjs gateway --port 18789 --verbose --allow-unconfigured
pause
"@
$launcherPath = "$installDir\启动网关.bat"
$launcherContent | Out-File $launcherPath -Encoding UTF8

# 创建桌面快捷方式
$WshShell = New-Object -ComObject WScript.Shell
$shortcut = $WshShell.CreateShortcut("$env:USERPROFILE\Desktop\OpenClaw 网关.lnk")
$shortcut.TargetPath = $launcherPath
$shortcut.WorkingDirectory = $installDir
$shortcut.Description = "OpenClaw AI 助手网关"
$shortcut.Save()

$openclawDir = "$env:USERPROFILE\.openclaw"
if (-not (Test-Path $openclawDir)) {
    New-Item -ItemType Directory -Path $openclawDir -Force | Out-Null
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  安装完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "安装路径: $installDir" -ForegroundColor White
Write-Host "桌面快捷方式: OpenClaw 网关.lnk" -ForegroundColor White
Write-Host "`n启动方式:" -ForegroundColor Cyan
Write-Host "  1. 双击桌面 'OpenClaw 网关' 快捷方式" -ForegroundColor White
Write-Host "  2. 或运行: $launcherPath" -ForegroundColor White
Write-Host "`n首次使用:" -ForegroundColor Cyan
Write-Host "  - 浏览器打开 http://127.0.0.1:18789" -ForegroundColor White
Write-Host "  - 配置 DeepSeek: 参考 $installDir\DEEPSEEK-SETUP.md" -ForegroundColor White
Write-Host ""

$response = Read-Host "是否立即启动网关? (Y/n)"
if ($response -ne "n" -and $response -ne "N") {
    Start-Process $launcherPath
}
