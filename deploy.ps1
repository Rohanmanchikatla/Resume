<#
PowerShell helper to initialize a git repo, commit the site, and push to GitHub.

Usage:
- If you have GitHub CLI (`gh`) installed: run `.uild.ps1` and follow prompts.
- If `gh` is not installed, the script will initialize and commit but you must create a remote and push manually.
#>

param(
  [string]$RepoName
)

function Ensure-GitInstalled {
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "Git is not installed or not in PATH. Please install Git first: https://git-scm.com/"
    exit 1
  }
}

Ensure-GitInstalled

if (-not (Test-Path .git)) {
  git init
  git branch -M main
}

git add -A
try { git commit -m "chore: initial resume site" -q } catch { Write-Host "No changes to commit or first commit already present." }

if (Get-Command gh -ErrorAction SilentlyContinue) {
  if (-not $RepoName) { $RepoName = Read-Host "Enter GitHub repo name (will be created under your account)" }
  if (-not $RepoName) { Write-Error "Repo name is required when using gh."; exit 1 }

  Write-Host "Creating repository via gh and pushing..."
  gh repo create $RepoName --public --source=. --remote=origin --push
  Write-Host "Repository created and pushed. GitHub Actions workflow will run and publish the site to GitHub Pages shortly." 
  Write-Host "Pages URL (approx): https://<your-github-username>.github.io/$RepoName/"
} else {
  if (-not $RepoName) { $RepoName = Read-Host "Enter GitHub repo name (used only for guidance)" }
  Write-Host "gh CLI not found. To finish deploy, run the following commands (replace <your-username> and $RepoName):"
  Write-Host "git remote add origin https://github.com/<your-username>/$RepoName.git"
  Write-Host "git push -u origin main"
  Write-Host "After pushing, the GitHub Actions workflow will publish the site to GitHub Pages." 
}
