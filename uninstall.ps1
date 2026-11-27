# TrulyTools - uninstaller.
# Run from Win+R or any PowerShell window (or Windows Settings > Apps > TrulyTools > Uninstall):
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/TrulyAsleep/TrulyTools-dist/main/uninstall.ps1 | iex"
#
# Removes the app and its shortcuts. The tools you installed in it, their settings and your
# Discord sign-in are KEPT (in %LOCALAPPDATA%\TrulyTools) unless you download this script and run
# it with the  -PurgeData  switch. A mod a tool put into a game stays in that game's mods folder.

param([switch]$PurgeData)

$ErrorActionPreference = 'Stop'

$Install = Join-Path $env:LOCALAPPDATA 'Programs\TrulyTools'
$Data    = Join-Path $env:LOCALAPPDATA 'TrulyTools'

Write-Host ''
Write-Host '  TRULYTOOLS - uninstalling' -ForegroundColor Cyan
Write-Host ''

# 1. Close the installed copy (its tools stop with it) so its files are not locked. A build it
#    fetched for itself (TrulyTools.update) goes first, or closing it would put that one in.
Remove-Item -LiteralPath ($Install + '.update') -Recurse -Force -ErrorAction SilentlyContinue
$running = @(Get-Process TrulyTools -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($Install + '\', [StringComparison]::OrdinalIgnoreCase) })
foreach ($p in $running) { [void]$p.CloseMainWindow() }
foreach ($p in $running) { if (-not $p.WaitForExit(10000)) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
if ($running) { Start-Sleep -Milliseconds 500 }

# 2. The program files.
if (Test-Path -LiteralPath $Install) {
  Remove-Item -LiteralPath $Install -Recurse -Force
  Write-Host '  Removed the program files.'
} else {
  Write-Host ('  No install found at ' + $Install)
}
# What a self-update left beside it (TrulyTools.old, TrulyTools.update-<id>).
Get-ChildItem -LiteralPath (Split-Path -Parent $Install) -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like 'TrulyTools.update*' -or $_.Name -eq 'TrulyTools.old' } |
  ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }

# 3. The shortcuts.
foreach ($dir in @([Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Desktop'))) {
  foreach ($name in @('TrulyTools.lnk', 'Uninstall TrulyTools.lnk')) {
    Remove-Item -LiteralPath (Join-Path $dir $name) -Force -ErrorAction SilentlyContinue
  }
}
Write-Host '  Removed the shortcuts.'

# 4. The "Apps & features" entry.
Remove-Item -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\TrulyTools' -Recurse -Force -ErrorAction SilentlyContinue

# 5. The tools and your data: kept unless -PurgeData.
if ($PurgeData) {
  if (Test-Path -LiteralPath $Data) {
    Remove-Item -LiteralPath $Data -Recurse -Force
    Write-Host '  Removed the tools, their settings and your Discord sign-in.' -ForegroundColor Yellow
  }
} elseif (Test-Path -LiteralPath $Data) {
  Write-Host ''
  Write-Host '  The tools you installed, their settings and your Discord sign-in were kept at:' -ForegroundColor DarkGray
  Write-Host ('    ' + $Data) -ForegroundColor DarkGray
  Write-Host '  To remove those too, download this script and run:  .\uninstall.ps1 -PurgeData' -ForegroundColor DarkGray
}

Write-Host ''
Write-Host '  Done - TrulyTools has been uninstalled.' -ForegroundColor Green
Write-Host ''
