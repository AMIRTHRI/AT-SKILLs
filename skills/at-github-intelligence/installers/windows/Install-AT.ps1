param([switch]$NoUpdate, [switch]$Console)
$ErrorActionPreference = 'Stop'
$repo = if ($env:AT_GITHUB_REPOSITORY) { $env:AT_GITHUB_REPOSITORY } else { 'AMIRTHRI/AT-GITHUB-INTELLIGENCE' }
$source = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$dest = if ($env:AT_SKILLS_HOME) { $env:AT_SKILLS_HOME } else { Join-Path $env:USERPROFILE '.at-github-intelligence/skills' }
$updated = $false
New-Item -ItemType Directory -Force -Path $dest | Out-Null
function Install-Bundle([string]$zip) {
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
  Expand-Archive -LiteralPath $zip -DestinationPath $tmp
  $root = Join-Path $tmp 'AT-GITHUB-INTELLIGENCE'
  if (!(Test-Path (Join-Path $root 'SKILL.md'))) { Remove-Item $tmp -Recurse -Force; throw 'Invalid release archive: SKILL.md missing' }
  $target = Join-Path $dest 'at-github-intelligence'
  New-Item -ItemType Directory -Force -Path $target | Out-Null
  Copy-Item (Join-Path $root '*') $target -Recurse -Force
  Remove-Item $tmp -Recurse -Force
}
if (!$NoUpdate) {
  try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -TimeoutSec 15
    $asset = $release.assets | Where-Object name -eq 'AT-GITHUB-INTELLIGENCE.zip' | Select-Object -First 1
    if ($asset) { $zip = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.zip'); Invoke-WebRequest $asset.browser_download_url -OutFile $zip -TimeoutSec 60; Install-Bundle $zip; Remove-Item $zip -Force; $updated = $true }
  } catch { Write-Host 'Self-update unavailable; using local package.' -ForegroundColor DarkYellow }
}
if (!$updated -and (Test-Path (Join-Path $source 'SKILL.md'))) { $target=Join-Path $dest 'at-github-intelligence'; New-Item -ItemType Directory -Force -Path $target | Out-Null; Copy-Item (Join-Path $source '*') $target -Recurse -Force }
$env:AT_SKILLS_HOME = $dest
if (!$Console -and $Host.Name -eq 'ConsoleHost') {
  try {
    Add-Type -AssemblyName PresentationFramework
    $window = New-Object Windows.Window
    $window.Title = 'AT | GitHub Intelligence'; $window.Width = 620; $window.Height = 430; $window.WindowStartupLocation = 'CenterScreen'; $window.Background = [Windows.Media.BrushConverter]::new().ConvertFromString('#10131A')
    $stack = New-Object Windows.Controls.StackPanel; $stack.Margin = '28'
    $title = New-Object Windows.Controls.TextBlock; $title.Text = 'AT  GITHUB INTELLIGENCE'; $title.FontSize = 26; $title.FontWeight = 'Bold'; $title.Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#FF5263'); $stack.Children.Add($title) | Out-Null
    $sub = New-Object Windows.Controls.TextBlock; $sub.Text = 'PROGRAMMER : AMIR TAHERI'; $sub.Margin = '0,4,0,18'; $sub.Foreground = 'White'; $stack.Children.Add($sub) | Out-Null
    $skills = Get-ChildItem $dest -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } | Sort-Object Name
    $list = New-Object Windows.Controls.ListBox; $list.Height = 220; $list.FontSize = 16; $list.Background = [Windows.Media.BrushConverter]::new().ConvertFromString('#1B202B'); $list.Foreground = 'White'
    foreach ($i in 0..($skills.Count-1)) { $item = New-Object Windows.Controls.ListBoxItem; $item.Content = ('{0}.  {1}' -f ($i+1),$skills[$i].Name); $item.Tag = $skills[$i].FullName; $list.Items.Add($item) | Out-Null }
    $stack.Children.Add($list) | Out-Null
    $button = New-Object Windows.Controls.Button; $button.Content = 'OPEN SELECTED SKILL'; $button.Margin = '0,16,0,0'; $button.Padding = '12'; $button.Background = [Windows.Media.BrushConverter]::new().ConvertFromString('#D5263E'); $button.Foreground = 'White'; $button.Add_Click({ if ($list.SelectedItem) { Start-Process (Join-Path $list.SelectedItem.Tag 'SKILL.md'); $window.Close() } }); $stack.Children.Add($button) | Out-Null
    $window.Content = $stack; [void]$window.ShowDialog()
  } catch { python (Join-Path $dest 'at-github-intelligence/app/at_launcher.py') }
} else { python (Join-Path $dest 'at-github-intelligence/app/at_launcher.py') }
