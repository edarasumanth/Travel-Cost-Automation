Write-Host "=== RELEASE PIPELINE STARTED ==="

# Read version
$version = Get-Content VERSION -ErrorAction Stop

if ([string]::IsNullOrWhiteSpace($version)) {
    Write-Error "VERSION file is empty. Aborting."
    exit 1
}

Write-Host "Releasing v$version"

# Build
./scripts/build.ps1
./scripts/package.ps1

# Git
git status
git add .
git commit -m "Release v$version"

# Tag safety
if (git tag | Select-String "v$version") {
    Write-Error "Tag v$version already exists"
    exit 1
}

git tag v$version
git push origin main
git push origin v$version

Write-Host "=== RELEASE v$version COMPLETED ==="
