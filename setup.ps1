# Windows version of setup.sh (PowerShell 5.1 or 7). Run it from the repo folder:
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1
# 1. creates the key pair that encrypts results (private half stays on this PC)
# 2. sets the ARTIFACT_PASSPHRASE secret
# 3. asks for your Claude token (subscription) or API key and stores it as a secret
# 4. asks for the GitHub token that reads the private code of the app under test, and stores it as a secret
# 5. commits and pushes the public key and the app's settings
param([string]$App = "myapp")   # the folder of apps/ to test
$ErrorActionPreference = "Continue"
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { Write-Host "Install the GitHub CLI: winget install --id GitHub.cli"; exit 1 }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host "Install Git: winget install --id Git.Git"; exit 1 }
gh auth status *> $null; if ($LASTEXITCODE -ne 0) { Write-Host "Run: gh auth login"; exit 1 }

# openssl ships with Git for Windows
$openssl = (Get-Command openssl -ErrorAction SilentlyContinue).Source
if (-not $openssl) {
  $gitDir = Split-Path (Split-Path (Get-Command git).Source)
  $openssl = @("$gitDir\usr\bin\openssl.exe", "$env:ProgramFiles\Git\usr\bin\openssl.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $openssl) { Write-Host "openssl not found: install Git for Windows (winget install --id Git.Git)"; exit 1 }

$file = "apps/$App/app.json"
if (-not (Test-Path $file)) { Write-Host "$file is missing"; exit 1 }
$source = (Get-Content -Raw -Encoding UTF8 $file | ConvertFrom-Json).source_repo
if ($source -eq "your-name/your-app") { Write-Host "First write your app in ${file}: source_repo and app_id"; exit 1 }
$repo = gh repo view --json nameWithOwner -q .nameWithOwner
Write-Host "Setting up agent testers for $repo"
if ((gh repo view --json visibility -q .visibility) -eq "PRIVATE") {
  Write-Host "Note: $repo is private. GitHub's runners are only free for public repos: here each macOS minute counts ten times against your Actions minutes."
}
$keyDir = Join-Path $HOME ".mobile-agent-testers"
New-Item -ItemType Directory -Force -Path $keyDir | Out-Null
$priv = Join-Path $keyDir (($repo -replace "/", "_") + ".pem")
if (-not (Test-Path $priv)) {
  & $openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out $priv
  Write-Host "Private key created: $priv (keep it safe, never commit it)"
}
& $openssl pkey -in $priv -pubout -out results_public.pem

$secrets = (gh secret list --json name -q ".[].name") -split "`n"
if ($secrets -notcontains "ARTIFACT_PASSPHRASE") {
  $bytes = New-Object byte[] 32; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
  $passphrase = ($bytes | ForEach-Object { $_.ToString("x2") }) -join ""
  $passphrase | gh secret set ARTIFACT_PASSPHRASE
  Remove-Variable passphrase
  Write-Host "Secret ARTIFACT_PASSPHRASE set"
}
if (($secrets -notcontains "CLAUDE_CODE_OAUTH_TOKEN") -and ($secrets -notcontains "ANTHROPIC_API_KEY")) {
  Write-Host ""
  Write-Host "Claude access. Either:"
  Write-Host "  1) a Claude Pro/Max subscription: run 'claude setup-token' in another terminal and paste the token"
  Write-Host "  2) an Anthropic API key (pay per token)"
  do { $choice = Read-Host "Choose 1 or 2" } while (($choice -ne "1") -and ($choice -ne "2"))
  $name = if ($choice -eq "2") { "ANTHROPIC_API_KEY" } else { "CLAUDE_CODE_OAUTH_TOKEN" }
  $prefix = if ($choice -eq "2") { "sk-ant-api" } else { "sk-ant-oat" }
  $kind = if ($choice -eq "2") { "Anthropic API key" } else { "token from claude setup-token" }
  if (($choice -eq "1") -and -not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host "Claude Code is not installed here: npm install -g @anthropic-ai/claude-code, then claude setup-token"
  }
  while ($true) {
    $secure = Read-Host "Paste it (hidden)" -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { $plain = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr) -replace '\s', '' }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
    if (-not $plain) { Write-Host "Nothing pasted, try again."; continue }
    if (-not $plain.StartsWith($prefix)) { Write-Host "Warning: it does not start with $prefix, like a $kind does." }
    if ($choice -eq "2") {
      # free endpoint, no tokens used; the key goes in a request header, not on a command line
      $status = 0
      try {
        $status = [int](Invoke-WebRequest -Uri "https://api.anthropic.com/v1/models" -Headers @{ "x-api-key" = $plain; "anthropic-version" = "2023-06-01" } -TimeoutSec 15 -UseBasicParsing -ErrorAction Stop).StatusCode
      } catch {
        if ($_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
      }
      if (($status -eq 401) -or ($status -eq 403)) { Write-Host "Anthropic refused this key ($status): paste another one."; continue }
      if ($status -eq 200) { Write-Host "Key checked with Anthropic." }
    }
    break
  }
  $plain | gh secret set $name
  Remove-Variable plain
  Write-Host "Secret $name set"
}

# The code of the app is in another repository. When that one is private, the run needs a token that only reads it
if ($source -and ($source -ne $repo) -and ($secrets -notcontains "SOURCE_REPO_TOKEN") -and ((gh repo view $source --json visibility -q .visibility) -ne "PUBLIC")) {
  Write-Host ""
  Write-Host "Access to the code of $source (private). Create a token that only reads it:"
  Write-Host "  1) open https://github.com/settings/personal-access-tokens/new"
  Write-Host "  2) Repository access: Only select repositories, then $source"
  Write-Host "  3) Permissions: add Contents, Read-only. Nothing else. Then Generate token"
  while ($true) {
    $secure = Read-Host "Paste it (hidden)" -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { $plain = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr) -replace '\s', '' }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
    if (-not $plain) { Write-Host "Nothing pasted, try again."; continue }
    # one read of the code with this token alone, so that a wrong one does not cost a run
    $status = 0
    try {
      $status = [int](Invoke-WebRequest -Uri "https://api.github.com/repos/$source/contents/" -Headers @{ Authorization = "Bearer $plain"; "User-Agent" = "setup" } -TimeoutSec 15 -UseBasicParsing -ErrorAction Stop).StatusCode
    } catch { }
    if ($status -eq 200) { break }
    Write-Host "This token cannot read the code of ${source}: check steps 2 and 3, then paste it again."
  }
  $plain | gh secret set SOURCE_REPO_TOKEN
  Remove-Variable plain
  Write-Host "Secret SOURCE_REPO_TOKEN set"
}

git add results_public.pem $file
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) { git commit -qm "Set up the testers"; git push -q; Write-Host "Public key and app settings committed and pushed" }
Write-Host ""
Write-Host "Done. Nothing has run yet. This starts two testers, on your Claude plan or key:"
Write-Host ("  gh workflow run agent-testers.yml" + $(if ($App -ne "myapp") { " -f app=$App" }))
Write-Host "Follow it:"
Write-Host "  gh run watch"
Write-Host "Then open the report:"
Write-Host "  powershell -ExecutionPolicy Bypass -File .\rapport.ps1"
