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

  Write-Host "`nAvailable skills:" -ForegroundColor Cyan
  for ($i = 0; $i -lt $skills.Count; $i++) { Write-Host ("  {0}. {1}" -f ($i + 1), $skills[$i].Name) -ForegroundColor White }
  Write-Host '  0. Exit' -ForegroundColor DarkGray
  $selectedSkills = @()
  if ($Host.Name -eq 'ConsoleHost' -and $PSVersionTable.PSEdition -eq 'Desktop') {
    try {
      Add-Type -AssemblyName PresentationFramework
      [xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="AT Skills" Height="520" Width="620" WindowStartupLocation="CenterScreen" Background="#10131A" Foreground="White" ResizeMode="NoResize"><Grid Margin="28"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions><TextBlock Text="AT  SKILLS" FontSize="30" FontWeight="Bold" Foreground="#FF5263"/><TextBlock Grid.Row="1" Text="PROGRAMMER : AMIR TAHERI  ·  Select skills to install" Margin="0,6,0,18" Foreground="#C5C9D3"/><ListBox Name="SkillList" Grid.Row="2" SelectionMode="Extended" Background="#1B202B" Foreground="White" BorderBrush="#343B49" FontSize="16" Padding="10"/><StackPanel Grid.Row="3" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0"><Button Name="Cancel" Content="CANCEL" Width="110" Margin="0,0,10,0" Padding="12" Background="#252B37" Foreground="White"/><Button Name="Install" Content="INSTALL SELECTED" Width="170" Padding="12" Background="#D5263E" Foreground="White" FontWeight="Bold"/></StackPanel></Grid></Window>
'@
      $window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
      $list = $window.FindName('SkillList')
      for ($i = 0; $i -lt $skills.Count; $i++) { $item = New-Object Windows.Controls.ListBoxItem; $item.Content = ('{0}.  {1}' -f ($i + 1), $skills[$i].Name); $item.Tag = $skills[$i].FullName; $list.Items.Add($item) | Out-Null }
      $list.SelectAll()
      $window.FindName('Install').Add_Click({ $window.DialogResult = $true; $window.Close() }.GetNewClosure())
      $window.FindName('Cancel').Add_Click({ $window.DialogResult = $false; $window.Close() }.GetNewClosure())
      if ($window.ShowDialog()) { foreach ($item in $list.SelectedItems) { $selectedSkills += $skills | Where-Object FullName -eq $item.Tag } } else { return }
    } catch { Write-AT 'Graphical selection unavailable; switching to numbered menu.' }
  }
  if ($selectedSkills.Count -eq 0) {
    $selection = Read-Host 'Choose number(s), comma-separated, or A for all'
    if ($selection -eq '0') { return }
    if ($selection -match '^[Aa]$') { $selectedSkills = $skills }
    else {
    foreach ($choice in ($selection -split ',')) {
      $number = 0
      if (-not [int]::TryParse($choice.Trim(), [ref]$number) -or $number -lt 1 -or $number -gt $skills.Count) { throw "Invalid skill selection: $choice" }
      $selectedSkills += $skills[$number - 1]
    }
    }
  }
  if ($selectedSkills.Count -eq 0) { return }

  $index = 0
  foreach ($skill in $selectedSkills) {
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

    $percent = 35 + [int](60 * $index / $selectedSkills.Count)
    Progress-AT $percent "Installed $($skill.Name)"
  }

  Progress-AT 100 "Installed $($selectedSkills.Count) skill(s) into $InstallRoot"
  Write-AT 'Future skill folders containing SKILL.md are discovered automatically on the next run.'
  Write-AT 'Reload the agent or start a new session if required.'
} finally {
  if (Test-Path -LiteralPath $tmp) {
    Remove-Item -LiteralPath $tmp -Recurse -Force
  }
}
