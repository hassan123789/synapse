#!/usr/bin/env pwsh
# pre-push-check.ps1 - CI と同等のチェックをローカルで実行
# 使用方法: .\scripts\pre-push-check.ps1

$ErrorActionPreference = "Stop"
$rootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $rootDir

Write-Host "🔍 Pre-push CI Check" -ForegroundColor Cyan
Write-Host "===================" -ForegroundColor Cyan

# 1. フォーマット自動修正
Write-Host "`n📝 Step 1/5: Auto-format" -ForegroundColor Yellow
dart format .
Write-Host "✅ Format applied" -ForegroundColor Green

# 2. Lint 自動修正
Write-Host "`n🔧 Step 2/5: Auto-fix lint issues" -ForegroundColor Yellow
dart fix --apply
Write-Host "✅ Lint fixes applied" -ForegroundColor Green

# 3. 静的解析
Write-Host "`n🔬 Step 3/5: Static Analysis" -ForegroundColor Yellow
flutter analyze
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Analysis failed. Some issues cannot be auto-fixed." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Analysis OK" -ForegroundColor Green

# 4. packages/core テスト
Write-Host "`n🧪 Step 4/5: Test packages/core" -ForegroundColor Yellow
Set-Location "$rootDir/packages/core"
flutter test
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ packages/core tests failed." -ForegroundColor Red
    exit 1
}
Write-Host "✅ packages/core tests passed" -ForegroundColor Green

# 5. packages/ui テスト
Write-Host "`n🧪 Step 5/5: Test packages/ui" -ForegroundColor Yellow
Set-Location "$rootDir/packages/ui"
flutter test
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ packages/ui tests failed." -ForegroundColor Red
    exit 1
}
Write-Host "✅ packages/ui tests passed" -ForegroundColor Green

# 完了
Set-Location $rootDir
Write-Host "`n🎉 All checks passed! Safe to push." -ForegroundColor Green
