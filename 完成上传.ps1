# OpenClaw 安装包 - 上传到 GitHub 的完整脚本
# 用法: .\完成上传.ps1
# 可选: 设置 $env:GITHUB_TOKEN 后运行，可跳过浏览器登录

$ErrorActionPreference = "Stop"
$ghExe = "C:\Users\Administrator\gh\bin\gh.exe"

Write-Host "=== OpenClaw 安装包上传到 GitHub ===" -ForegroundColor Cyan

# 若已有 Token，用 API 创建仓库并推送
if ($env:GITHUB_TOKEN) {
    Write-Host "`n使用 GITHUB_TOKEN 上传..." -ForegroundColor Yellow
    $headers = @{
        Authorization = "Bearer $env:GITHUB_TOKEN"
        Accept = "application/vnd.github.v3+json"
    }
    try {
        Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Method Post -Headers $headers `
            -Body (@{name="openclaw-installer"; private=$false} | ConvertTo-Json) -ContentType "application/json"
        Write-Host "仓库已创建。" -ForegroundColor Green
    } catch {
        if ($_.Exception.Response.StatusCode.value__ -eq 422) { Write-Host "Repo may already exist." -ForegroundColor Yellow }
        else { throw }
    }
    git remote remove origin 2>$null
    git remote add origin "https://x-access-token:$($env:GITHUB_TOKEN)@github.com/kevinkaiever-cloud/openclaw-installer.git"
    git push -u origin main
    git remote set-url origin "https://github.com/kevinkaiever-cloud/openclaw-installer.git"
    Write-Host "`n上传完成: https://github.com/kevinkaiever-cloud/openclaw-installer" -ForegroundColor Green
    exit 0
}

# 使用 gh CLI
Write-Host "`n[1/4] 检查 GitHub 登录..." -ForegroundColor Yellow
if ((& $ghExe auth status 2>&1) -match "not logged") {
    Write-Host "未登录。即将打开浏览器，请完成认证。" -ForegroundColor Yellow
    Start-Process "https://github.com/login/device"
    & $ghExe auth login -p https -h github.com -w
}

Write-Host "`n[2/4] 创建仓库并推送..." -ForegroundColor Yellow
& $ghExe repo create kevinkaiever-cloud/openclaw-installer --public --source=. --remote=origin --push 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "`n上传完成！" -ForegroundColor Green
    exit 0
}

git remote remove origin 2>$null
git remote add origin https://github.com/kevinkaiever-cloud/openclaw-installer.git
git push -u origin main
Write-Host "`n上传完成: https://github.com/kevinkaiever-cloud/openclaw-installer" -ForegroundColor Green
