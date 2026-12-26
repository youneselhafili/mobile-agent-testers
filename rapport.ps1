# Downloads and decrypts a finished run on this PC, then opens its report in Darija:
#   powershell -ExecutionPolicy Bypass -File .\rapport.ps1            the last run
#   powershell -ExecutionPolicy Bypass -File .\rapport.ps1 -Run 123   another one
param([string]$Run = "")
$ErrorActionPreference = "Continue"
$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git) { Write-Host "Install Git: winget install --id Git.Git"; exit 1 }
# Git's own bash: the "bash" of Windows is WSL, where neither gh nor the key is
$bash = @((Join-Path (Split-Path (Split-Path $git)) "bin\bash.exe"), "$env:ProgramFiles\Git\bin\bash.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $bash) { Write-Host "Git Bash not found: winget install --id Git.Git"; exit 1 }
# The Microsoft Store puts a python that does nothing: only one that runs counts
$python = @("python", "py", "python3") | Where-Object { (Get-Command $_ -ErrorAction SilentlyContinue) -and ((& $_ -c "print(7)" 2>$null) -eq "7") } | Select-Object -First 1
if (-not $python) { Write-Host "Install Python: winget install --id Python.Python.3.13, then open a new PowerShell"; exit 1 }

if (-not $Run) { $Run = gh run list --workflow agent-testers.yml --status completed -L 1 --json databaseId -q ".[0].databaseId" }
if (-not $Run) { Write-Host "No finished run yet. Follow it: gh run watch"; exit 1 }
& $bash scripts/collect.sh $Run
if ($LASTEXITCODE -ne 0) { exit 1 }
$env:PYTHONUTF8 = "1"
& $python scripts/rapport.py "runs/$Run"
if ($LASTEXITCODE -eq 0) { Invoke-Item "runs/$Run/RAPPORT.html" }
