param(
  [string]$RepoUrl = "https://github.com/AMIRTHRI/AT-SKILLs.git",
  [string]$Branch = "main",
  [string]$InstallRoot = "$HOME\.agents\skills"
)
$ErrorActionPreference = 'Stop'

function Write-AT([string]$Message) {
  Write-Host "[AT] $Message" -ForegroundColor Red
}
function Progress-AT([int]$Percent,[string]$Message) {
  Write-Progress -Activity 'AT SKILLS INSTALLER' -Status $Message -PercentComplete $Percent
  Write-AT "$Percent%  $Message"
}

Write-Host '===============================================' -ForegroundColor Red
Write-Host ' AT | PROGRAMMER : AMIR TAHERI' -ForegroundColor Red
Write-Host '===============================================' -ForegroundColor Red
Write-AT "GitHub: https://github.com/AMIRTHRI/AT-SKILLs"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw 'Git is required. Install Git for Windows and retry.'
}
New-Item -ItemType Directory -Force -Path $InstallRoot | Out-Null
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("at-skills-" + [guid]::NewGuid())

try {
  Progress-AT 10 'Checking Windows and prerequisites'
  git clone --depth 1 --branch $Branch $RepoUrl $tmp | Out-Null
  if ($LASTEXITCODE -ne 0) {
    throw 'Git clone failed. Check repository URL, branch, network, and permissions.'
  }

  Progress-AT 35 'Discovering skill folders'
  $skillsRoot = Join-Path $tmp 'skills'
  if (-not (Test-Path $skillsRoot)) { throw 'Repository does not contain skills/.' }
  $skills = @(Get-ChildItem -LiteralPath $skillsRoot -Directory |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') })
  if ($skills.Count -eq 0) { throw 'No valid skill folders containing SKILL.md were found.' }

  $index = 0
  foreach ($skill in $skills) {
    $index++
    $destination = Join-Path $InstallRoot $skill.Name
    $stage = Join-Path $InstallRoot ".$($skill.Name).staging.$PID"
    $backup = Join-Path $InstallRoot ".$($skill.Name).backup.$PID"

    if (Test-Path $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
    if (Test-Path $backup) { Remove-Item -LiteralPath $backup -Recurse -Force }
    Copy-Item -LiteralPath $skill.FullName -Destination $stage -Recurse

    if (-not (Test-Path -LiteralPath (Join-Path $stage 'SKILL.md'))) {
      throw "Invalid skill package: $($skill.Name)"
    }

    $hadPrevious = Test-Path -LiteralPath $destination
    if ($hadPrevious) { Move-Item -LiteralPath $destination -Destination $backup }
    try {
      Move-Item -LiteralPath $stage -Destination $destination
    } catch {
      if ($hadPrevious -and (Test-Path -LiteralPath $backup)) {
        Move-Item -LiteralPath $backup -Destination $destination
      }
      throw
    }
    if (Test-Path -LiteralPath $backup) {
      Remove-Item -LiteralPath $backup -Recurse -Force
    }

    $percent = 35 + [int](60 * $index / $skills.Count)
    Progress-AT $percent "Installed $($skill.Name)"
  }

  Progress-AT 100 "Installed $($skills.Count) skill(s) into $InstallRoot"
  Write-AT 'Future skill folders containing SKILL.md are discovered automatically on the next run.'
  Write-AT 'Reload the agent or start a new session if required.'
} finally {
  if (Test-Path -LiteralPath $tmp) {
    Remove-Item -LiteralPath $tmp -Recurse -Force
  }
}
