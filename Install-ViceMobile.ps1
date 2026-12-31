<#
.SYNOPSIS
    Vice Mobile v1.5 — Interactive Installer / Updater / Uninstaller (VISE-style).
    Drag-and-drop your GTA VI / VISE root folder (containing exe, vise_core.dll / ViceHook.dll, mods, scripts).
    Automatically backs up ONLY files that are actually overwritten, and restores them cleanly on uninstall.
#>

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$ModName       = 'Vice Mobile'
$ModVersion    = '1.5'
$SourceRoot    = if ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }
$StateRelPath  = 'mods\.vice_mobile_manifest.json'
$BackupRelDir  = 'mods\.vice_mobile_backup'

function Write-Banner {
    Clear-Host
    Write-Host ''
    Write-Host '  ============================================================' -ForegroundColor Magenta
    Write-Host "    $ModName v$ModVersion  -  GTA VI / VISE Installer" -ForegroundColor White
    Write-Host '    by ziggra4  |  Install / Update / Uninstall' -ForegroundColor DarkGray
    Write-Host '  ============================================================' -ForegroundColor Magenta
    Write-Host ''
}

function Clean-PathInput([string]$raw) {
    if ([string]::IsNullOrWhiteSpace($raw)) { return '' }
    $p = $raw.Trim()
    # Handle drag-and-drop quoted paths (and PowerShell '& ' prefix if any)
    if ($p.StartsWith('&')) { $p = $p.Substring(1).Trim() }
    $p = $p.Trim('"').Trim("'")
    # Strip trailing backslash unless drive root like D:\
    if ($p.Length -gt 3 -and ($p.EndsWith('\') -or $p.EndsWith('/'))) {
        $p = $p.TrimEnd('\', '/')
    }
    return $p
}

function Test-GameRunning {
    $procs = Get-Process -Name 'vodka-continued*' -ErrorAction SilentlyContinue |
        Where-Object { $_.ProcessName -notlike '*launcher*' }
    return ($null -ne $procs -and @($procs).Count -gt 0)
}

function Test-ViseFolder([string]$dir) {
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        return @{ Ok = $false; Reason = "Folder does not exist: $dir" }
    }
    $hasExe   = ($null -ne (Get-ChildItem -LiteralPath $dir -Filter '*.exe' -File -ErrorAction SilentlyContinue | Select-Object -First 1))
    $hasVise  = (Test-Path -LiteralPath (Join-Path $dir 'vise_core.dll')) -or
                (Test-Path -LiteralPath (Join-Path $dir 'ViceHook.dll')) -or
                (Test-Path -LiteralPath (Join-Path $dir 'vise.ini')) -or
                (Test-Path -LiteralPath (Join-Path $dir 'plugins\vise-luau.asi'))
    $hasDirs  = (Test-Path -LiteralPath (Join-Path $dir 'mods')) -or
                (Test-Path -LiteralPath (Join-Path $dir 'scripts'))

    if (-not ($hasExe -or $hasVise -or $hasDirs)) {
        return @{ Ok = $false; Reason = 'This folder does not look like a GTA VI / VISE launcher directory (no .exe, vise_core.dll/ViceHook.dll, mods, or scripts found).' }
    }
    return @{ Ok = $true; HasExe = $hasExe; HasVise = $hasVise; HasDirs = $hasDirs }
}

function Get-SourceFiles {
    $list = @()
    foreach ($sub in @('scripts', 'mods')) {
        $base = Join-Path $SourceRoot $sub
        if (-not (Test-Path -LiteralPath $base -PathType Container)) { continue }
        Get-ChildItem -LiteralPath $base -Recurse -File | ForEach-Object {
            $rel = $_.FullName.Substring($SourceRoot.Length + 1).Replace('/', '\')
            $list += [PSCustomObject]@{
                FullPath = $_.FullName
                RelPath  = $rel
            }
        }
    }
    return $list
}

function Remove-EmptyDirsUp([string]$startDir, [string]$stopDir) {
    $cur = $startDir
    while ($cur -and ($cur.Length -gt $stopDir.Length) -and (Test-Path -LiteralPath $cur -PathType Container)) {
        $items = Get-ChildItem -LiteralPath $cur -Force -ErrorAction SilentlyContinue
        if (@($items).Count -eq 0) {
            Remove-Item -LiteralPath $cur -Force -ErrorAction SilentlyContinue
            $cur = Split-Path -Parent $cur
        } else {
            break
        }
    }
}

function Read-Manifest([string]$gameDir) {
    $path = Join-Path $gameDir $StateRelPath
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    try {
        return (Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json)
    } catch {
        return $null
    }
}

function Write-Manifest([string]$gameDir, $manifestObj) {
    $path = Join-Path $gameDir $StateRelPath
    $parent = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    $manifestObj | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $path -Encoding UTF8
}

function Get-FileHashSha256([string]$path) {
    return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Install-Mod([string]$gameDir) {
    if (Test-GameRunning) {
        Write-Host ''
        Write-Host '  [!] GTA VI (vodka-continued.exe) is currently running!' -ForegroundColor Red
        Write-Host '      Close the game completely before installing or updating.' -ForegroundColor Yellow
        return
    }

    $srcFiles = Get-SourceFiles
    if ($srcFiles.Count -eq 0) {
        Write-Host ''
        Write-Host '  [!] No mod files found next to this installer (expected scripts\ and mods\).' -ForegroundColor Red
        return
    }

    $existing = Read-Manifest $gameDir
    $prevInstalled = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $backedUpSet   = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $backupDir     = Join-Path $gameDir $BackupRelDir

    if ($null -ne $existing) {
        if ($existing.installed) {
            foreach ($f in $existing.installed) { [void]$prevInstalled.Add([string]$f) }
        }
        if ($existing.backedUp) {
            foreach ($f in $existing.backedUp) { [void]$backedUpSet.Add([string]$f) }
        }
    }

    Write-Host ''
    $modeLabel = if ($null -ne $existing) { "Updating from v$($existing.version) to v$ModVersion" } else { "Installing $ModName v$ModVersion" }
    Write-Host "  [*] $modeLabel into:" -ForegroundColor Cyan
    Write-Host "      $gameDir" -ForegroundColor White
    Write-Host ''

    $newInstalled = New-Object 'System.Collections.Generic.List[string]'
    $newlyBacked  = 0
    $skippedSame  = 0

    foreach ($sf in $srcFiles) {
        $rel = $sf.RelPath
        $dst = Join-Path $gameDir $rel

        if (Test-Path -LiteralPath $dst -PathType Leaf) {
            # Only back up if the destination existed AND is NOT already owned by our previous install
            # AND is NOT already backed up AND actually differs from what we are writing.
            $ownedByUs   = $prevInstalled.Contains($rel)
            $alreadyBak  = $backedUpSet.Contains($rel)
            if ((-not $ownedByUs) -and (-not $alreadyBak)) {
                $srcHash = Get-FileHashSha256 $sf.FullPath
                $dstHash = Get-FileHashSha256 $dst
                if ($srcHash -ne $dstHash) {
                    $bakPath = Join-Path $backupDir $rel
                    $bakParent = Split-Path -Parent $bakPath
                    if (-not (Test-Path -LiteralPath $bakParent)) {
                        New-Item -ItemType Directory -Path $bakParent -Force | Out-Null
                    }
                    Copy-Item -LiteralPath $dst -Destination $bakPath -Force
                    [void]$backedUpSet.Add($rel)
                    $newlyBacked++
                } else {
                    $skippedSame++
                }
            }
        }

        $dstParent = Split-Path -Parent $dst
        if (-not (Test-Path -LiteralPath $dstParent)) {
            New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
        }
        Copy-Item -LiteralPath $sf.FullPath -Destination $dst -Force
        [void]$newInstalled.Add($rel)
    }

    # Check for conflicting real-iphone\prop_am_smartphone_*.zft files (move to backup so Vice Mobile takes priority)
    $conflictDir = Join-Path $gameDir 'mods\stream\real-iphone'
    $conflictsMoved = 0
    if (Test-Path -LiteralPath $conflictDir -PathType Container) {
        $conflictFiles = Get-ChildItem -LiteralPath $conflictDir -Filter 'prop_am_smartphone_*.zft' -File -ErrorAction SilentlyContinue
        foreach ($cf in $conflictFiles) {
            $rel = $cf.FullName.Substring($gameDir.Length + 1).Replace('/', '\')
            if (-not $backedUpSet.Contains($rel)) {
                $bakPath = Join-Path $backupDir $rel
                $bakParent = Split-Path -Parent $bakPath
                if (-not (Test-Path -LiteralPath $bakParent)) {
                    New-Item -ItemType Directory -Path $bakParent -Force | Out-Null
                }
                Move-Item -LiteralPath $cf.FullName -Destination $bakPath -Force
                [void]$backedUpSet.Add($rel)
                $conflictsMoved++
            } else {
                Remove-Item -LiteralPath $cf.FullName -Force
            }
        }
    }

    $manifest = [ordered]@{
        mod         = $ModName
        version     = $ModVersion
        installedAt = (Get-Date).ToString('o')
        installed   = @($newInstalled)
        backedUp    = @($backedUpSet)
    }
    Write-Manifest $gameDir $manifest

    Write-Host '  [+] Installation / update complete!' -ForegroundColor Green
    Write-Host "      Files deployed:       $($newInstalled.Count)" -ForegroundColor Gray
    if ($newlyBacked -gt 0 -or $conflictsMoved -gt 0) {
        Write-Host "      Files backed up:      $newlyBacked overwritten, $conflictsMoved conflicting .zft moved" -ForegroundColor Yellow
        Write-Host "      Backup location:      $backupDir" -ForegroundColor DarkGray
    } else {
        Write-Host '      Files backed up:      0 (no existing files were replaced)' -ForegroundColor DarkGray
    }
    Write-Host ''
    Write-Host '  [i] Tip: VISE 1.2.2+ is recommended.' -ForegroundColor Cyan
    Write-Host '      If textures appear gray on the very first launch after installing,' -ForegroundColor DarkGray
    Write-Host '      restart the game once and everything will load normally.' -ForegroundColor DarkGray
}

function Uninstall-Mod([string]$gameDir) {
    if (Test-GameRunning) {
        Write-Host ''
        Write-Host '  [!] GTA VI (vodka-continued.exe) is currently running!' -ForegroundColor Red
        Write-Host '      Close the game completely before uninstalling.' -ForegroundColor Yellow
        return
    }

    $manifest  = Read-Manifest $gameDir
    $backupDir = Join-Path $gameDir $BackupRelDir

    if ($null -eq $manifest) {
        Write-Host ''
        Write-Host '  [!] No Vice Mobile manifest found in this folder.' -ForegroundColor Yellow
        $ans = Read-Host '      Fallback: remove files matching this package list anyway? (y/N)'
        if ($ans -notin @('y','Y','yes','YES')) {
            Write-Host '      Cancelled.' -ForegroundColor DarkGray
            return
        }
        $removed = 0
        foreach ($sf in (Get-SourceFiles)) {
            $dst = Join-Path $gameDir $sf.RelPath
            if (Test-Path -LiteralPath $dst -PathType Leaf) {
                Remove-Item -LiteralPath $dst -Force
                Remove-EmptyDirsUp (Split-Path -Parent $dst) $gameDir
                $removed++
            }
        }
        Write-Host "  [+] Removed $removed file(s)." -ForegroundColor Green
        return
    }

    Write-Host ''
    Write-Host "  [*] Uninstalling $ModName v$($manifest.version) from:" -ForegroundColor Cyan
    Write-Host "      $gameDir" -ForegroundColor White

    $removed  = 0
    $restored = 0

    $backedUpSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    if ($manifest.backedUp) {
        foreach ($b in $manifest.backedUp) { [void]$backedUpSet.Add([string]$b) }
    }

    if ($manifest.installed) {
        foreach ($rel in $manifest.installed) {
            $dst = Join-Path $gameDir ([string]$rel)
            if (Test-Path -LiteralPath $dst -PathType Leaf) {
                Remove-Item -LiteralPath $dst -Force
                Remove-EmptyDirsUp (Split-Path -Parent $dst) $gameDir
                $removed++
            }
        }
    }

    foreach ($rel in $backedUpSet) {
        $bak = Join-Path $backupDir $rel
        $dst = Join-Path $gameDir $rel
        if (Test-Path -LiteralPath $bak -PathType Leaf) {
            $parent = Split-Path -Parent $dst
            if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
            Move-Item -LiteralPath $bak -Destination $dst -Force
            $restored++
        }
    }

    if (Test-Path -LiteralPath $backupDir) { Remove-Item -LiteralPath $backupDir -Recurse -Force -ErrorAction SilentlyContinue }
    $manifestPath = Join-Path $gameDir $StateRelPath
    if (Test-Path -LiteralPath $manifestPath) { Remove-Item -LiteralPath $manifestPath -Force -ErrorAction SilentlyContinue }

    Write-Host ''
    Write-Host '  [+] Uninstall complete!' -ForegroundColor Green
    Write-Host "      Files removed:        $removed" -ForegroundColor Gray
    Write-Host "      Originals restored:   $restored" -ForegroundColor Gray
}

# -- Main Interactive Flow --
Write-Banner
Write-Host '  Choose an action:' -ForegroundColor White
Write-Host '    [1] Install / Update Vice Mobile' -ForegroundColor Green
Write-Host '    [2] Uninstall Vice Mobile' -ForegroundColor Yellow
Write-Host '    [Q] Quit' -ForegroundColor DarkGray
Write-Host ''

$choice = ''
while ($choice -notin @('1','2','q','Q')) {
    $choice = (Read-Host '  Enter choice [1/2/Q]').Trim()
}
if ($choice -in @('q','Q')) {
    Write-Host '  Bye!' -ForegroundColor DarkGray
    exit 0
}

Write-Host ''
Write-Host '  Drag & drop your GTA VI / VISE launcher folder here and press Enter' -ForegroundColor White
Write-Host '  (the folder containing .exe, vise_core.dll / ViceHook.dll, mods\, scripts\):' -ForegroundColor DarkGray
Write-Host ''

$targetDir = ''
while ($true) {
    $raw = Read-Host '  Folder path'
    $candidate = Clean-PathInput $raw
    if ([string]::IsNullOrWhiteSpace($candidate)) {
        Write-Host '  [!] Path cannot be empty. Try again.' -ForegroundColor Red
        continue
    }
    $check = Test-ViseFolder $candidate
    if (-not $check.Ok) {
        Write-Host "  [!] $($check.Reason)" -ForegroundColor Red
        continue
    }
    $targetDir = $candidate
    Write-Host "  [ok] Valid folder detected (exe=$($check.HasExe), vise=$($check.HasVise), mods/scripts=$($check.HasDirs))" -ForegroundColor DarkGreen
    break
}

if ($choice -eq '1') {
    Install-Mod $targetDir
} else {
    Uninstall-Mod $targetDir
}
Write-Host ''
