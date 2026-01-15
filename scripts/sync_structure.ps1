Write-Host "=== PROJECT STRUCTURE SYNC STARTED ==="

# Helper function
function Ensure-Dir($path) {
    if (!(Test-Path $path)) {
        Write-Host "Creating $path"
        New-Item -ItemType Directory -Path $path | Out-Null
    }
}

Ensure-Dir "src"
Ensure-Dir "src/services"
Ensure-Dir "src/utils"
Ensure-Dir "src/templates"
Ensure-Dir "src/static"
Ensure-Dir "scripts"

# Move app.py
if (Test-Path "app.py") {
    Write-Host "Moving app.py -> src/app.py"
    Move-Item app.py src/ -Force
}

# Move services
if (Test-Path "services") {
    Write-Host "Moving services/ -> src/services/"
    Move-Item services src/ -Force
}

# Move utils
if (Test-Path "utils") {
    Write-Host "Moving utils/ -> src/utils/"
    Move-Item utils src/ -Force
}

# Move templates
if (Test-Path "templates") {
    Write-Host "Moving templates/ -> src/templates/"
    Move-Item templates src/ -Force
}

# Move static
if (Test-Path "static") {
    Write-Host "Moving static/ -> src/static/"
    Move-Item static src/ -Force
}

# Ensure __init__.py files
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

Write-Host "=== PROJECT STRUCTURE SYNC COMPLETED ==="
