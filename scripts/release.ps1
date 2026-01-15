Write-Host "=== RELEASE PIPELINE STARTED ==="

# Read version safely
$version = Get-Content VERSION -ErrorAction Stop

if ([string]::IsNullOrWhiteSpace($version)) {
    Write-Error "VERSION file is empty. Aborting release."
    exit 1
}

Write-Host "Releasing version v$version"

# Build & package
./scripts/build.ps1
./scripts/package.ps1

# Git operations
git status
git add .
git commit -m "Release v$version"

# Tag safely
if (git tag | Select-String "v$version") {
    Write-Error "Tag v$version already exists. Aborting."
    exit 1
}

git tag v$version
git push origin main
git push origin v$version

Write-Host "=== RELEASE v$version COMPLETED SUCCESSFULLY ==="
