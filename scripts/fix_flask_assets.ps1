Write-Host "=== FIXING FLASK TEMPLATE & STATIC STRUCTURE ==="

# Ensure src exists
if (!(Test-Path "src")) {
    New-Item -ItemType Directory -Path "src" | Out-Null
}

# Move templates
if (Test-Path "templates") {
    Write-Host "Moving templates/ -> src/templates/"
    Move-Item templates src/ -Force
}
elseif (!(Test-Path "src/templates")) {
    Write-Warning "templates folder not found"
}

# Move static
if (Test-Path "static") {
    Write-Host "Moving static/ -> src/static/"
    Move-Item static src/ -Force
}
elseif (!(Test-Path "src/static")) {
    Write-Warning "static folder not found"
}

Write-Host "=== FLASK ASSETS FIX COMPLETED ==="
