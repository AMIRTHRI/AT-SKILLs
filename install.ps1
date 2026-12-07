param([string]$RepoUrl = "https://github.com/AMIRTHRI/AT-SKILLs.git", [string]$Branch = "main", [string]$InstallRoot = "$HOME\.agents\skills")
$ErrorActionPreference = 'Stop'
function Write-AT($Message) { Write-Host "[AT] $Message" -ForegroundColor Red }
function Progress-AT($Percent,$Message) { Write-Progress -Activity 'AT SKILLS INSTALLER' -Status $Message -PercentComplete $Percent; Write-AT "$Percent%  $Message" }
Write-Host '===============================================' -ForegroundColor Red
Write-Host ' AT  |  PROGRAMMER : AMIR TAHERI' -ForegroundColor Red
Write-Host '===============================================' -ForegroundColor Red
Write-AT 'GitHub: https://github.com/AMIRTHRI/AT-SKILLs'
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git is required. Install Git for Windows and retry.' }
New-Item -ItemType Directory -Force -Path $InstallRoot | Out-Null
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("at-skills-" + [guid]::NewGuid())
try {
  Progress-AT 10 'Checking Windows and prerequisites'
  git clone --depth 1 --branch $Branch $RepoUrl $tmp | Out-Null
  if ($LASTEXITCODE -ne 0) { throw 'Git clone failed. Check repository URL, branch, network, and permissions.' }
  Progress-AT 45 'Discovering skill folders'
  $skillsRoot = Join-Path $tmp 'skills'
  if (-not (Test-Path $skillsRoot)) { throw 'Repository does not contain skills/.' }
  $skills = Get-ChildItem $skillsRoot -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }
  if (-not $skills) { throw 'No valid skill folders containing SKILL.md were found.' }
  $i=0
  foreach ($skill in $skills) {
    $i++; $dest=Join-Path $InstallRoot $skill.Name; $stage="$dest.staging"
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
    Copy-Item $skill.FullName $stage -Recurse
    if (-not (Test-Path (Join-Path $stage 'SKILL.md'))) { throw "Invalid skill: $($skill.Name)" }
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Move-Item $stage $dest
    $pct=45+[int](45*$i/$skills.Count); Progress-AT $pct "Installed $($skill.Name)"
  }
  Progress-AT 100 "Installed $($skills.Count) skill(s) into $InstallRoot"
  Write-AT 'Done. Reload the agent or start a new session if required.'
} finally { if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force } }
