# ============================================================
# watch-and-deploy.ps1
# Save ANY file in this folder → auto git commit + push
# → GitHub Actions pipeline triggers → production updates
#
# Usage: Right-click → Run with PowerShell
#        OR: powershell -ExecutionPolicy Bypass -File watch-and-deploy.ps1
# ============================================================

$folder  = $PSScriptRoot
$repo    = "https://github.com/ankilmodi/cicd"
$branch  = "main"
$ignore  = @(".git", ".vercel", ".env.local", "node_modules")
$debounce = 3   # seconds to wait after last change before committing

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " CI/CD File Watcher — Auto Deploy" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Watching: $folder" -ForegroundColor Green
Write-Host " Branch  : $branch"
Write-Host " Remote  : $repo"
Write-Host " Save any file → auto commit + push"
Write-Host " → GitHub Actions runs → production updates"
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Verify git identity
$name  = git -C $folder config user.name
$email = git -C $folder config user.email
if (-not $name) {
    Write-Host "ERROR: git user.name not set. Run:" -ForegroundColor Red
    Write-Host "  git config --global user.name 'Your Name'"
    Write-Host "  git config --global user.email 'you@example.com'"
    exit 1
}
Write-Host "Git identity : $name <$email>" -ForegroundColor Green
Write-Host ""

# Set up FileSystemWatcher
$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $folder
$watcher.IncludeSubdirectories = $true
$watcher.EnableRaisingEvents   = $true
$watcher.NotifyFilter = [System.IO.NotifyFilters]::LastWrite -bor
                        [System.IO.NotifyFilters]::FileName  -bor
                        [System.IO.NotifyFilters]::DirectoryName

$lastFire   = [DateTime]::MinValue
$pendingFile = ""

$action = {
  param($source, $e)
  # Skip git/vercel internals
  $rel = $e.FullPath.Replace($folder, "").TrimStart("\")
  foreach ($ig in $ignore) { if ($rel.StartsWith($ig)) { return } }
  if ($rel -match '\\\.git\\|/\.git/') { return }

  $script:pendingFile = $e.FullPath
  $script:lastFire    = [DateTime]::Now
}

Register-ObjectEvent $watcher "Changed" -Action $action | Out-Null
Register-ObjectEvent $watcher "Created" -Action $action | Out-Null
Register-ObjectEvent $watcher "Renamed" -Action $action | Out-Null

Write-Host "Watcher active. Ctrl+C to stop." -ForegroundColor Yellow
Write-Host ""

try {
  while ($true) {
    Start-Sleep -Milliseconds 500

    if ($pendingFile -ne "" -and
        ([DateTime]::Now - $lastFire).TotalSeconds -ge $debounce) {

      $file = $pendingFile; $pendingFile = ""

      $rel = $file.Replace($folder + "\", "")
      Write-Host "──────────────────────────────────────────" -ForegroundColor DarkGray
      Write-Host "[$(Get-Date -f 'HH:mm:ss')] File saved: $rel" -ForegroundColor White

      # Stage all changes
      Write-Host "  [1/4] git add -A" -ForegroundColor Cyan
      git -C $folder add -A

      # Check if there is anything to commit
      $status = git -C $folder status --porcelain
      if (-not $status) {
        Write-Host "  No changes to commit (file already up to date)." -ForegroundColor DarkGray
        continue
      }

      # Commit with descriptive message
      $msg = "auto: save $rel [$(Get-Date -f 'yyyy-MM-dd HH:mm:ss')]"
      Write-Host "  [2/4] git commit: $msg" -ForegroundColor Cyan
      git -C $folder commit -m $msg

      # Push
      Write-Host "  [3/4] git push origin $branch" -ForegroundColor Cyan
      $pushResult = git -C $folder push origin $branch 2>&1
      if ($LASTEXITCODE -ne 0) {
        Write-Host "  PUSH FAILED: $pushResult" -ForegroundColor Red
        Write-Host "  Tip: run 'git pull origin $branch --rebase' first." -ForegroundColor Yellow
        continue
      }

      Write-Host "  [4/4] PUSHED ✔  Pipeline triggered!" -ForegroundColor Green
      Write-Host ""
      Write-Host "  Pipeline : $repo/actions" -ForegroundColor Blue
      Write-Host "  Production (Pages) : https://ankilmodi.github.io/cicd/" -ForegroundColor Blue
      Write-Host "  Production (Vercel): https://cicd-rust-psi.vercel.app" -ForegroundColor Blue
      Write-Host ""
    }
  }
} finally {
  $watcher.EnableRaisingEvents = $false
  $watcher.Dispose()
  Write-Host "Watcher stopped." -ForegroundColor Yellow
}
