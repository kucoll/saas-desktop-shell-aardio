$ErrorActionPreference = "Stop"

# 1. 自动从 F7 编译出的 EXE 文件属性中提取最新版本号
$exePath = ".\dist\SaaSDesktopShell_aardio.exe"
if (-not (Test-Path $exePath)) { throw "未找到 $exePath，请先在 aardio 中按 F7 生成 EXE！" }

$rawVer = (Get-Item $exePath).VersionInfo.ProductVersion
$version = ($rawVer -split '\.')[0..2] -join '.'

# 替换为你的 aardio 仓库地址
$repoSlug = "kucoll/saas-desktop-shell-aardio"
$releaseBaseUrl = "https://github.com/$repoSlug/releases/download/v$version"

$artifactDir = ".\release_artifacts\v$version"
if (Test-Path $artifactDir) { Remove-Item $artifactDir -Recurse -Force }
New-Item -ItemType Directory -Path $artifactDir | Out-Null

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " 开始打包并发布 aardio 客户端 | 版本: v$version" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 2. 归档绿色免安装单文件版
$portableExeName = "SaaSDesktopShell_v${version}_Portable.exe"
Copy-Item $exePath "$artifactDir\$portableExeName"

# 3. 调用 Inno Setup 封装安装版 Setup.exe（支持云端静默热更新）
$isccPath = "D:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if (-not (Test-Path $isccPath)) { throw "未找到 ISCC.exe: $isccPath" }

$setupName = "SaaSDesktopShell_Setup_v${version}.exe"
& $isccPath "/DMyAppVersion=$version" "/DSourceDir=.\dist" "/DOutDir=$artifactDir" ".\setup.iss"
if ($LASTEXITCODE -ne 0) { throw "Inno Setup 编译失败" }

# 4. 生成最新的 version.json 并同步提交到仓库 main 分支
$versionManifest = @{
    latestVersion      = $version
    minRequiredVersion = $version
    releaseNotes       = "1. 客户端外壳更新至 v$version`n2. 屏蔽各类网页操作快捷键（屏蔽 Ctrl+U (查看源码)、Ctrl+P (打印)、Ctrl+S (另存为)等）"
    downloadUrl        = "$releaseBaseUrl/$setupName"
    portableUrl        = "$releaseBaseUrl/$portableExeName"
} | ConvertTo-Json -Depth 3

$versionManifest | Out-File -FilePath "$artifactDir\version.json" -Encoding utf8
Copy-Item "$artifactDir\version.json" ".\version.json" -Force

# 提交所有代码变更（若有变更则提交，无变更则跳过不报错）
git add .
git commit -m "release: update v$version" 2>$null
git push origin main


# 5. 调用 GitHub CLI (gh) 一键创建 Release 并上传绿色版与安装版附件


# 同步 Git 标签到最新提交，并发布或覆盖更新 GitHub Release
Write-Host "正在同步标签 v$version 到最新代码提交..." -ForegroundColor Yellow
git tag -f "v$version"
git push -f origin "v$version"

# GitHub Release 智能发布：如果该版本 Release 已存在则强制覆盖附件，不存在则新建
Write-Host "正在同步安装包到 GitHub Releases (v$version)..." -ForegroundColor Yellow
# 临时允许外部命令输出 stderr，避免 "release not found" 触发致命中断
$ErrorActionPreference = "Continue"
gh release view "v$version" >$null 2>&1
$releaseExists = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = "Stop"


if ($releaseExists) {
    Write-Host "检测到 v$version 已存在，正在强制覆盖更新附件..." -ForegroundColor Cyan
    gh release upload "v$version" "$artifactDir\*" --clobber
} else {
    Write-Host "正在创建新版本 Release v$version..." -ForegroundColor Cyan
    gh release create "v$version" "$artifactDir\*" --title "v$version" --notes "自动构建发布 v$version"
}

Write-Host "==========================================================" -ForegroundColor Green
Write-Host " 发布全部完成！公网直链已生效: $releaseBaseUrl/$setupName" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
