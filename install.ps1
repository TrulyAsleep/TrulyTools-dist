# TrulyTools - installer.
# Run from Win+R or any PowerShell window:
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/TrulyAsleep/TrulyTools-dist/main/install.ps1 | iex"
# It installs the newest finished build. TrulyTools then updates itself (it fetches a new build and asks
# before it puts it in), and so do the tools inside it; re-running this line also updates it. It never
# downgrades: a newer install is left alone unless $env:TT_FORCE = '1'. $env:TT_CHANNEL = 'beta' takes
# the newest build of all, betas included.
#
# For a test: $env:TT_TEST_DIR = '<folder>' installs there instead, with no shortcuts, no Apps
# entry, and nothing started. $env:TT_TEST_ZIP = '<zip>' installs that zip instead of a download.

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$Repo    = 'TrulyAsleep/TrulyTools-dist'
$Test    = $env:TT_TEST_DIR
$Install = if ($Test) { [IO.Path]::GetFullPath($Test) } else { Join-Path $env:LOCALAPPDATA 'Programs\TrulyTools' }
$AppExe  = Join-Path $Install 'TrulyTools.exe'
$Api     = @{ 'User-Agent' = 'TrulyTools-install'; 'Accept' = 'application/vnd.github+json' }

Write-Host ''
Write-Host '  TRULYTOOLS - installing' -ForegroundColor Cyan
Write-Host ''

# 1. The newest finished build: the release with the highest version, betas (v1.0.1-beta.1) left out
#    unless they are asked for or there is nothing else. By version, not by date. The "feed" release is
#    the tool list the app reads, not a build, and has no version tag.
$VersionTag = '^[vV]\d+(\.\d+)+([-+].*)?$'
$AppZipRx   = '^TrulyTools-\d[0-9A-Za-z.+-]*\.zip$'
# v1.0.1-beta.2 -> '00001.00000.00001.0.00002': as text, in the order of versions, a finished build after its betas.
function Get-BuildOrder([string]$tag) {
  $m = [regex]::Match($tag, '^[vV](\d{1,5})\.(\d{1,5})\.(\d{1,5})(?:-[A-Za-z]+\.(\d{1,5}))?$')
  if (-not $m.Success) { return '' }
  '{0:D5}.{1:D5}.{2:D5}.{3}.{4:D5}' -f [int]$m.Groups[1].Value, [int]$m.Groups[2].Value, [int]$m.Groups[3].Value,
    $(if ($m.Groups[4].Success) { 0 } else { 1 }), $(if ($m.Groups[4].Success) { [int]$m.Groups[4].Value } else { 0 })
}
$ver = ''; $ZipUrl = ''; $digest = ''
if ($env:TT_TEST_ZIP) {
  $ZipUrl = [IO.Path]::GetFullPath($env:TT_TEST_ZIP)
} else {
  try {
    $all = @((Invoke-RestMethod ('https://api.github.com/repos/' + $Repo + '/releases?per_page=100') -Headers $Api) |
      Where-Object { -not $_.draft -and $_.tag_name -match $VersionTag } | Sort-Object { Get-BuildOrder $_.tag_name } -Descending)
    $rel = $all | Where-Object { $env:TT_CHANNEL -eq 'beta' -or $_.tag_name -notmatch '-' } | Select-Object -First 1
    if (-not $rel) { $rel = $all | Select-Object -First 1 }
  } catch {
    throw 'Could not reach the list of TrulyTools builds on GitHub - check the connection and try again in a minute.'
  }
  if (-not $rel) { throw 'No TrulyTools build is published yet - nothing was changed.' }
  $asset = $rel.assets | Where-Object { $_.name -match $AppZipRx } | Select-Object -First 1
  if (-not $asset) { throw ('Build ' + $rel.tag_name + ' has no TrulyTools zip attached yet - try again in a minute. Nothing was changed.') }
  $ver = $rel.tag_name.TrimStart('v', 'V')
  $ZipUrl = $asset.browser_download_url
  if ($asset.PSObject.Properties['digest'] -and "$($asset.digest)" -like 'sha256:*') { $digest = "$($asset.digest)".Substring(7).ToLowerInvariant() }
}

# 2. Never downgrade. FileVersion is the number part of the version, which is all this needs.
if ($ver -and (Test-Path -LiteralPath $AppExe) -and -not $env:TT_FORCE) {
  try {
    $have = [version](Get-Item -LiteralPath $AppExe).VersionInfo.FileVersion
    $want = [version](($ver -split '-')[0] + '.0')
    if ($have -gt $want) {
      Write-Host ('  The installed TrulyTools ' + $have + ' is newer than ' + $ver + ' - keeping it.') -ForegroundColor Yellow
      Write-Host "  (Set `$env:TT_FORCE = '1' to reinstall anyway.)"
      Write-Host ''
      return
    }
  } catch { }
}

# 3. Close the installed copy so its files are not locked: asked first, so its tools stop as they
#    should, then made to. Only the copy in the install folder: never another TrulyTools. A build
#    it fetched for itself (TrulyTools.update, beside the folder) goes first: closing it would put
#    that one in, under this install.
Remove-Item -LiteralPath ($Install + '.update') -Recurse -Force -ErrorAction SilentlyContinue
$running = @(Get-Process TrulyTools -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($Install + '\', [StringComparison]::OrdinalIgnoreCase) })
if ($running) {
  Write-Host '  Closing TrulyTools...'
  foreach ($p in $running) { [void]$p.CloseMainWindow() }
  foreach ($p in $running) { if (-not $p.WaitForExit(10000)) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } }
  Start-Sleep -Milliseconds 500
}

# 4. Download (self-contained: no .NET install needed). The progress bar slows Windows
#    PowerShell's download a lot, so it is off while it runs.
$tmp = Join-Path $env:TEMP ('trulytools_' + [guid]::NewGuid().ToString('N') + '.zip')
if ($env:TT_TEST_ZIP) {
  Copy-Item -LiteralPath $ZipUrl -Destination $tmp
} else {
  Write-Host ('  Downloading TrulyTools ' + $ver + ' (about 70 MB)...')
  $pp = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'
  try { Invoke-WebRequest -Uri $ZipUrl -OutFile $tmp -UseBasicParsing } finally { $ProgressPreference = $pp }
  if ($digest) {
    $got = (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($got -ne $digest) {
      Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
      throw 'The download did not arrive whole (its checksum is wrong) - nothing was changed. Try again.'
    }
  }
}

# 5. Unpack to a stage first, so a bad download changes nothing; then replace the program folder.
#    Only the program lives there: the tools, their data and the Discord sign-in are kept in
#    %LOCALAPPDATA%\TrulyTools and are not touched. Paths are taken literally throughout (a user
#    name with [ ] in it would turn a -Path into a wildcard).
$stage = Join-Path $env:TEMP ('trulytools_stage_' + [guid]::NewGuid().ToString('N'))
Write-Host '  Unpacking...'
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::ExtractToDirectory($tmp, $stage)
Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
if (-not (Test-Path -LiteralPath (Join-Path $stage 'TrulyTools.exe'))) {
  Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
  throw 'The download is not a TrulyTools build (no TrulyTools.exe inside) - nothing was changed.'
}
if (Test-Path -LiteralPath $Install) { Remove-Item -LiteralPath $Install -Recurse -Force -ErrorAction SilentlyContinue }
[IO.Directory]::CreateDirectory($Install) | Out-Null
Get-ChildItem -LiteralPath $stage -Force | Copy-Item -Destination $Install -Recurse -Force
Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
if (-not (Test-Path -LiteralPath $AppExe)) { throw ('The install looks incomplete - ' + $AppExe + ' is missing.') }
# What a self-update left beside the folder (TrulyTools.update, .old, .update-<id>) is not needed now.
Get-ChildItem -LiteralPath (Split-Path -Parent $Install) -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -like ((Split-Path -Leaf $Install) + '.update*') -or $_.Name -eq ((Split-Path -Leaf $Install) + '.old') } |
  ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }

# The exe carries the version the app itself shows; prefer it over the tag.
try { $exeVer = (Get-Item -LiteralPath $AppExe).VersionInfo.ProductVersion; if ($exeVer) { $ver = $exeVer.Trim() } } catch { }

# The mark that this folder is the installer's, holding TrulyTools and nothing else: with it,
# Settings > Uninstall TrulyTools may remove the folder (a copy unzipped by hand may not).
$mark = '{ "by": "install.ps1", "version": "' + $ver + '", "at": "' + (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') + '" }'
[IO.File]::WriteAllText((Join-Path $Install 'install.json'), $mark)

if ($Test) {
  Write-Host ('  Test install of TrulyTools ' + $ver + ' in ' + $Install + ' (no shortcuts, not started).') -ForegroundColor Green
  Write-Host ''
  return
}

# 6. Start Menu + Desktop shortcuts, and an uninstall shortcut on the Start Menu.
$psExe        = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$UninstallArg = '-NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/' + $Repo + '/main/uninstall.ps1 | iex"'
$shell = New-Object -ComObject WScript.Shell
foreach ($dir in @([Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Desktop'))) {
  $lnk = $shell.CreateShortcut((Join-Path $dir 'TrulyTools.lnk'))
  $lnk.TargetPath       = $AppExe
  $lnk.WorkingDirectory = $Install
  $lnk.Description      = 'TrulyTools'
  $lnk.Save()
}
$ulnk = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'Uninstall TrulyTools.lnk'))
$ulnk.TargetPath       = $psExe
$ulnk.Arguments        = $UninstallArg
$ulnk.WorkingDirectory = $env:TEMP
$ulnk.Description      = 'Uninstall TrulyTools'
$ulnk.Save()

# 7. An "Apps & features" entry, so it can be removed from Windows Settings too.
$reg = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\TrulyTools'
New-Item -Path $reg -Force | Out-Null
New-ItemProperty -Path $reg -Name 'DisplayName'     -Value 'TrulyTools'                   -Force | Out-Null
New-ItemProperty -Path $reg -Name 'Publisher'       -Value 'TrulyAsleep'                  -Force | Out-Null
New-ItemProperty -Path $reg -Name 'DisplayIcon'     -Value $AppExe                        -Force | Out-Null
New-ItemProperty -Path $reg -Name 'InstallLocation' -Value $Install                       -Force | Out-Null
New-ItemProperty -Path $reg -Name 'UninstallString' -Value ($psExe + ' ' + $UninstallArg) -Force | Out-Null
New-ItemProperty -Path $reg -Name 'NoModify' -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path $reg -Name 'NoRepair' -PropertyType DWord -Value 1 -Force | Out-Null
if ($ver) { New-ItemProperty -Path $reg -Name 'DisplayVersion' -Value $ver -Force | Out-Null }

Write-Host ''
Write-Host ('  Done - starting TrulyTools ' + $ver + '.') -ForegroundColor Green
Write-Host '  (It is on your Start Menu and Desktop as "TrulyTools".)'
Write-Host ''
Start-Process -FilePath $AppExe -WorkingDirectory $Install
