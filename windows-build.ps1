# Launch the GitHub Actions build from Windows PowerShell.
# Requires GitHub CLI (gh) and an authenticated account with write access.
$ErrorActionPreference = "Stop"

$repo = Read-Host "GitHub repository (owner/name)"
if ([string]::IsNullOrWhiteSpace($repo) -or $repo -notmatch "^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$") {
    throw "Enter repository as owner/name."
}

gh auth status
if ($LASTEXITCODE -ne 0) {
    throw "Sign in first with: gh auth login"
}

$filename = Read-Host "Installer filename at MACOS_INSTALLER_URL [SnowLeopard.dmg]"
if ([string]::IsNullOrWhiteSpace($filename)) { $filename = "SnowLeopard.dmg" }

gh workflow run build.yml --repo $repo `
  --field installer_filename=$filename `
  --field target_device="ASUS K42J" `
  --field macos_target="10.6.8 Snow Leopard" `
  --field graphics_profile="ATI Mobility Radeon HD 5470"

if ($LASTEXITCODE -ne 0) {
    throw "Workflow dispatch failed. Confirm workflow is on the default branch and gh has repo write access."
}

Write-Host "Build request sent. Open Actions to view the run and download its artifact."
gh run list --repo $repo --workflow build.yml --limit 3
