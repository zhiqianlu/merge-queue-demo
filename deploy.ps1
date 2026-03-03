# Deploy Merge Queue Demo
Remove-Item Env:\GITHUB_TOKEN -ErrorAction SilentlyContinue

Write-Host "Step 1: Creating GitHub repository..." -ForegroundColor Yellow
$repoName = "merge-queue-demo"
$createResult = gh api user/repos -X POST -f name="$repoName" -f description="Testing GitHub merge queue feature" -f private=false 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "Repository created" -ForegroundColor Green
    $repoUrl = ($createResult | ConvertFrom-Json).html_url
} else {
    if ($createResult -match "already exists") {
        Write-Host "Repository already exists" -ForegroundColor Yellow
        $user = gh api user --jq '.login'
        $repoUrl = "https://github.com/$user/$repoName"
    } else {
        Write-Host "Failed to create repository: $createResult" -ForegroundColor Red
        exit 1
    }
}

Write-Host "`nStep 2: Pushing code..." -ForegroundColor Yellow
cd C:\Users\zhiqlu\Desktop\merge-queue-demo
$user = gh api user --jq '.login'
git remote remove origin 2>$null
git remote add origin "https://github.com/$user/$repoName.git"
git branch -M main
git push -u origin main -f

if ($LASTEXITCODE -eq 0) {
    Write-Host "Code pushed successfully" -ForegroundColor Green
} else {
    Write-Host "Failed to push code" -ForegroundColor Red
    exit 1
}

Write-Host "`nStep 3: Waiting for workflow..." -ForegroundColor Yellow
Start-Sleep -Seconds 3
Write-Host "Workflow file deployed" -ForegroundColor Green

Write-Host "`n=== DEPLOYMENT COMPLETE ===" -ForegroundColor Green
Write-Host "Repository: $repoUrl" -ForegroundColor Blue
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "1. Configure branch protection at: $repoUrl/settings/branches"
Write-Host "2. Add rule for 'main': Require status checks (test) + Require merge queue"
Write-Host "3. Run: .\create-test-pr.ps1"
