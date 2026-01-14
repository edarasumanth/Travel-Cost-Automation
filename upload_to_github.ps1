param(
  [string]$ProjectPath = (Get-Location).Path,
  [string]$RepoName = "Travel-Cost-Automation",
  [ValidateSet("public","private")]
  [string]$Visibility = "public"
)

Set-StrictMode -Version Latest
Set-Location -Path $ProjectPath

Write-Host "Project path: $ProjectPath"
if (-not (Test-Path ".gitignore")) {
  @"
__pycache__/
*.pyc
.venv/
.env
instance/
*.sqlite3
*.log
.vscode/
*.egg-info/
build/
dist/
"@ | Out-File -FilePath .gitignore -Encoding utf8
  Write-Host "Created .gitignore"
}

if (-not (Test-Path "README.md")) {
  @"
# Travel Cost Automation

Run locally:

1. Activate venv:
   PowerShell:
   .\.venv\Scripts\Activate.ps1

2. Install deps:
   pip install -r requirements.txt

3. Run app:
   python app.py
"@ | Out-File -FilePath README.md -Encoding utf8
  Write-Host "Created README.md"
}

if (-not (Test-Path "docs")) { New-Item -ItemType Directory -Path "docs" | Out-Null }

$py = Join-Path $ProjectPath ".venv\Scripts\python.exe"
if (Test-Path $py) {
  Write-Host "Generating requirements.txt from venv..."
  & $py -m pip freeze > requirements.txt
  Write-Host "requirements.txt generated"
} else {
  Write-Host "No .venv/python found; skipping automatic requirements.txt generation."
}

if (-not (Test-Path ".git")) {
  git init
  Write-Host "Initialized git repository"
}

git add -A

$hasCommits = (& git rev-parse --verify HEAD 2>$null) -ne $null
$staged = (& git diff --cached --name-only)
if ($staged) {
  git commit -m "Initial commit: Travel Cost Automation"
  Write-Host "Committed project files"
} elseif (-not $hasCommits) {
  git commit --allow-empty -m "Initial commit: Travel Cost Automation"
  Write-Host "Created initial empty commit"
} else {
  Write-Host "No changes to commit"
}

git branch -M main 2>$null

$ghExists = (Get-Command gh -ErrorAction SilentlyContinue) -ne $null
if (-not $ghExists) {
  Write-Host "GitHub CLI 'gh' not found. Install from https://cli.github.com/ and run 'gh auth login' then re-run this script."
  exit 1
}

$auth = & gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Host "You are not authenticated to GitHub via gh. Run: gh auth login"
  exit 1
}

try {
  if ($Visibility -eq "private") {
    gh repo create $RepoName --private --source=. --remote=origin --push --confirm
  } else {
    gh repo create $RepoName --public --source=. --remote=origin --push --confirm
  }
  Write-Host "Repository created and pushed."
} catch {
  Write-Host "gh repo create failed or repo exists; attempting to set remote and push."
  $remoteExists = (& git remote -v) -match "origin"
  if (-not $remoteExists) {
    $repoUrl = Read-Host "Enter existing repo URL (HTTPS or SSH) to add as origin"
    if ($repoUrl) {
      git remote add origin $repoUrl
      git push -u origin main
      Write-Host "Pushed to provided remote."
    } else {
      Write-Host "No remote provided. Aborting."
      exit 1
    }
  } else {
    git push -u origin main
    Write-Host "Pushed to existing origin."
  }
}

try {
  $json = gh repo view $RepoName --json url 2>$null | ConvertFrom-Json
  if ($json.url) { Write-Host "Repo URL: $($json.url)" }
  else { gh repo view --web }
} catch {
  gh repo view --web
}

Write-Host "Done."
