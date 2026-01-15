Write-Host "=== FIXING PROJECT STRUCTURE ==="

# Ensure src exists
if (!(Test-Path "src")) {
    Write-Host "Creating src/ directory"
    New-Item -ItemType Directory -Path "src" | Out-Null
}

# Move services folder
if (Test-Path "services") {
    Write-Host "Moving services/ -> src/services/"
    Move-Item services src/ -Force
}
elseif (!(Test-Path "src/services")) {
    Write-Warning "services folder not found"
}

# Move utils folder
if (Test-Path "utils") {
    Write-Host "Moving utils/ -> src/utils/"
    Move-Item utils src/ -Force
}
elseif (!(Test-Path "src/utils")) {
    Write-Warning "utils folder not found"
}

# Ensure __init__.py exists
$initFiles = @(
    "src/services/__init__.py",
    "src/utils/__init__.py"
)

foreach ($file in $initFiles) {
    if (!(Test-Path $file)) {
        Write-Host "Creating $file"
        New-Item -ItemType File -Path $file | Out-Null
    }
}

# Ensure app.py is inside src
if (Test-Path "app.py") {
    Write-Host "Moving app.py -> src/app.py"
    Move-Item app.py src/ -Force
}

Write-Host "=== STRUCTURE FIX COMPLETED ==="
