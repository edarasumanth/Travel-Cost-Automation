param(
  [string]$ProjectPath = (Get-Location).Path,
  [string]$ZipName = "Travel Cost Automation.zip"
)

Set-StrictMode -Version Latest
Set-Location -Path $ProjectPath

# Create docs and helper files if missing
if (-not (Test-Path ".\docs")) { New-Item -ItemType Directory -Path .\docs | Out-Null }

if (-not (Test-Path ".\gitignore")) {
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
"@ | Out-File -FilePath .\gitignore -Encoding utf8
}

if (-not (Test-Path "README.md")) {
  @"
# Travel Cost Automation

Run locally:

1. Activate venv (PowerShell):
   .\.venv\Scripts\Activate.ps1

2. Install deps:
   pip install -r requirements.txt

3. Run app:
   python app.py
"@ | Out-File -FilePath README.md -Encoding utf8
}

# PACKAGING and USAGE docs
@"
# PACKAGING

Included:
- Project source files and folders
- requirements.txt
- README.md
- docs/
Excluded:
- .venv/
- local runtime artifacts

How created:
- requirements.txt regenerated from .venv if present.
- Project copied to a temp folder with exclusions, then zipped.
"@ | Out-File -FilePath .\docs\PACKAGING.md -Encoding utf8

@"
# USAGE

Prereqs:
- Python 3.x
- Virtual environment created and activated
- Install deps: pip install -r requirements.txt

Run:
- PowerShell:
  .\.venv\Scripts\Activate.ps1
  python app.py
"@ | Out-File -FilePath .\docs\USAGE.md -Encoding utf8

# Regenerate requirements.txt if venv present
$py = Join-Path $ProjectPath ".venv\Scripts\python.exe"
if (Test-Path $py) {
  Write-Host "Generating requirements.txt from venv..."
  & $py -m pip freeze > requirements.txt
  Write-Host "requirements.txt generated"
} else {
  Write-Host "No .venv/python found; skipping requirements.txt generation."
}

# Prepare temp copy excluding .venv and common IDE dirs
$temp = Join-Path $env:TEMP ("tca_pkg_" + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $temp | Out-Null

# Use robocopy for robust copy (exclude .venv, .git, .vs)
$excludeDirs = @(".venv",".git",".vs")
$xdArgs = $excludeDirs | ForEach-Object { "/XD `"$ProjectPath\$_`"" } | Out-String
# Robocopy command
$robocopyCmd = "robocopy `"$ProjectPath`" `"$temp`" /E /COPY:DAT /R:1 /W:1 /XD `"$ProjectPath\.venv`" `"$ProjectPath\.git`" `"$ProjectPath\.vs`" /NFL /NDL"
Write-Host "Copying project to temp folder..."
Invoke-Expression $robocopyCmd | Out-Null

# Create ZIP in Downloads
$destZip = Join-Path $env:USERPROFILE ("Downloads\" + $ZipName)
if (Test-Path $destZip) { Remove-Item -Force $destZip }

Write-Host "Creating ZIP: $destZip"
Compress-Archive -Path (Join-Path $temp '*') -DestinationPath $destZip -Force

# Compute SHA256
$hash = Get-FileHash -Path $destZip -Algorithm SHA256

# Cleanup temp
Remove-Item -Recurse -Force $temp

Write-Host "Package created: $destZip"
Write-Host ("Size (bytes): " + (Get-Item $destZip).Length)
Write-Host ("SHA256: " + $hash.Hash)