# OpenClaw Installer - Upload to GitHub
# Usage: .\完成上传.ps1
# Or: $env:GITHUB_TOKEN="ghp_xxx"; .\完成上传.ps1

$ErrorActionPreference = "Stop"
$ghExe = "C:\Users\Administrator\gh\bin\gh.exe"
$repoUrl = "https://github.com/kevinkaiever-cloud/openclaw-installer"

Write-Host "=== OpenClaw Installer - Upload to GitHub ===" -ForegroundColor Cyan

$tokenFile = Join-Path (Split-Path $MyInvocation.MyCommand.Path) ".github-token"
if (-not $env:GITHUB_TOKEN -and (Test-Path $tokenFile)) {
    $env:GITHUB_TOKEN = (Get-Content $tokenFile -Raw).Trim()
}

if ($env:GITHUB_TOKEN) {
    Write-Host "`nUsing GITHUB_TOKEN..." -ForegroundColor Yellow
    $headers = @{
        Authorization = "Bearer $env:GITHUB_TOKEN"
        Accept = "application/vnd.github.v3+json"
    }
    try {
        Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Method Post -Headers $headers `
            -Body (@{name="openclaw-installer"; private=$false} | ConvertTo-Json) -ContentType "application/json"
        Write-Host "Repo created." -ForegroundColor Green
    } catch {
        if ($_.Exception.Response.StatusCode.value__ -eq 422) { Write-Host "Repo may exist." -ForegroundColor Yellow }
        else { throw }
    }
    git remote remove origin 2>$null
    git remote add origin "https://x-access-token:$($env:GITHUB_TOKEN)@github.com/kevinkaiever-cloud/openclaw-installer.git"
    git push -u origin main
    git remote set-url origin "https://github.com/kevinkaiever-cloud/openclaw-installer.git"
    Write-Host "`nDone: $repoUrl" -ForegroundColor Green
    exit 0
}

Write-Host "`n[1/4] Check GitHub login..." -ForegroundColor Yellow
$ghStatus = ""
try { $ghStatus = & $ghExe auth status 2>&1 | Out-String } catch { $ghStatus = $_.Exception.Message }
if ($ghStatus -match "not logged") {
    Write-Host "Not logged in. Opening browser..." -ForegroundColor Yellow
    Start-Process "https://github.com/login/device"
    & $ghExe auth login -p https -h github.com -w
}

Write-Host "`n[2/4] Create repo and push..." -ForegroundColor Yellow
& $ghExe repo create kevinkaiever-cloud/openclaw-installer --public --source=. --remote=origin --push 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "`nDone!" -ForegroundColor Green
    exit 0
}

git remote remove origin 2>$null
git remote add origin https://github.com/kevinkaiever-cloud/openclaw-installer.git
git push -u origin main
Write-Host "`nDone: $repoUrl" -ForegroundColor Green
