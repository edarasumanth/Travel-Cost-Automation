Write-Host "=== PACKAGE STEP ==="

if (Test-Path dist) { Remove-Item dist -Recurse -Force }
if (Test-Path build) { Remove-Item build -Recurse -Force }
if (Test-Path *.spec) { Remove-Item *.spec -Force }

. .\.venv\Scripts\Activate.ps1

pyinstaller `
  --onefile `
  --clean `
  --name MyPythonApp `
  --paths src `
  --collect-submodules services `
  --collect-submodules utils `
  src/app.py

Write-Host "Executable created in dist/"
