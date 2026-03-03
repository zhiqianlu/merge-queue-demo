# 创建测试 PR 来验证 Merge Queue
Remove-Item Env:\GITHUB_TOKEN -ErrorAction SilentlyContinue

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "创建测试 PR..." -ForegroundColor Yellow
Write-Host "=====================================" -ForegroundColor Cyan

cd C:\Users\zhiqlu\Desktop\merge-queue-demo

# 创建测试分支
$branchName = "test-merge-queue-$(Get-Date -Format 'MMddHHmmss')"
git checkout -b $branchName

# 添加测试改动
Add-Content -Path "app.py" -Value "`n# Test feature"
Add-Content -Path "app.py" -Value "def test_feature():"
Add-Content -Path "app.py" -Value "    print('Testing merge queue!')"

git add app.py
git commit -m "feat: Add test feature for merge queue"
git push origin $branchName

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 推送分支失败" -ForegroundColor Red
    exit 1
}

Write-Host "✅ 测试分支已推送" -ForegroundColor Green

# 创建 PR
Write-Host "`n创建 Pull Request..." -ForegroundColor Yellow
$user = gh api user --jq '.login'
$prUrl = gh pr create --title "测试 Merge Queue 功能" --body "这是一个测试 PR，用于验证 merge queue 功能。`n`n等待 CI 检查通过后，点击 **Merge when ready** 按钮。" --base main --head $branchName 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ PR 创建成功！" -ForegroundColor Green
    Write-Host "`nPR 地址: $prUrl" -ForegroundColor Blue
    
    Write-Host "`n=====================================" -ForegroundColor Cyan
    Write-Host "📋 验证步骤：" -ForegroundColor Cyan
    Write-Host "=====================================" -ForegroundColor Cyan
    Write-Host "1. 访问 PR 页面: $prUrl" -ForegroundColor White
    Write-Host "2. 等待 CI 检查通过（test 和 build job）" -ForegroundColor White
    Write-Host "3. 点击 'Merge when ready' 按钮（不是普通的 Merge）" -ForegroundColor White
    Write-Host "4. 查看临时分支: https://github.com/$user/merge-queue-demo/branches" -ForegroundColor White
    Write-Host "   应该会看到 'gh-readonly-queue/main/pr-X-xxxxx' 分支" -ForegroundColor White
    
    # 自动打开 PR 页面
    Start-Process $prUrl
} else {
    Write-Host "❌ PR 创建失败: $prUrl" -ForegroundColor Red
    Write-Host "`n你可以手动创建 PR:" -ForegroundColor Yellow
    Write-Host "gh pr create --title '测试 Merge Queue' --body '测试' --base main --head $branchName" -ForegroundColor White
}
