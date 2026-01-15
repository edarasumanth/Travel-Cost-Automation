Write-Host "=== RELEASE PIPELINE STARTED ==="

$version = Get-Content VERSION

./scripts/build.ps1
./scripts/package.ps1

git status
git add .
git commit -m "Release v$version"
git tag v$version
git push origin main
git push origin v$version

Write-Host "=== RELEASE v$version COMPLETED ==="
