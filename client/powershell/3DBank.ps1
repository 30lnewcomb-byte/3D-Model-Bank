# 3D Model Bank - Local Router
#
# First milestone: safely route local 3D files between watched folders.
# Cloud upload/download will be added in a later milestone.

[CmdletBinding()]
param(
    [switch]$Once
)

$ErrorActionPreference = 'Stop'

$Root = Join-Path $env:USERPROFILE '3D Model Bank'
$ToCloud = Join-Path $Root 'To Cloud'
$KeepLocal = Join-Path $Root 'Keep Local'
$FromCloud = Join-Path $Root 'From Cloud'
$Errors = Join-Path $Root 'Errors'
$LogFile = Join-Path $Root 'router.log'

$ModelExtensions = @(
    '.stl', '.3mf', '.obj', '.step', '.stp', '.gcode', '.amf',
    '.ply', '.off', '.glb', '.gltf', '.blend', '.fbx'
)

function Initialize-Folders {
    foreach ($Folder in @($Root, $ToCloud, $KeepLocal, $FromCloud, $Errors)) {
        if (-not (Test-Path -LiteralPath $Folder)) {
            New-Item -ItemType Directory -Path $Folder -Force | Out-Null
        }
    }
}

function Write-Log {
    param([string]$Message)
    $Line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | $Message"
    Add-Content -LiteralPath $LogFile -Value $Line
    Write-Host $Line
}

function Get-SafeDestination {
    param(
        [string]$DestinationFolder,
        [string]$FileName
    )

    $Candidate = Join-Path $DestinationFolder $FileName
    if (-not (Test-Path -LiteralPath $Candidate)) {
        return $Candidate
    }

    $Base = [IO.Path]::GetFileNameWithoutExtension($FileName)
    $Extension = [IO.Path]::GetExtension($FileName)
    $Index = 2

    do {
        $Candidate = Join-Path $DestinationFolder "${Base} ($Index)$Extension"
        $Index++
    } while (Test-Path -LiteralPath $Candidate)

    return $Candidate
}

function Process-Folder {
    param(
        [string]$SourceFolder,
        [string]$DestinationFolder,
        [string]$ActionName
    )

    Get-ChildItem -LiteralPath $SourceFolder -File | ForEach-Object {
        $File = $_

        if ($ModelExtensions -notcontains $File.Extension.ToLowerInvariant()) {
            Write-Log "Skipped unknown file type: $($File.Name)"
            return
        }

        try {
            # Give newly-created/downloaded files a moment to finish writing.
            Start-Sleep -Milliseconds 500

            $Destination = Get-SafeDestination -DestinationFolder $DestinationFolder -FileName $File.Name
            Move-Item -LiteralPath $File.FullName -Destination $Destination
            Write-Log "$ActionName: $($File.Name) -> $Destination"
        }
        catch {
            Write-Log "ERROR processing $($File.Name): $($_.Exception.Message)"
        }
    }
}

Initialize-Folders
Write-Log '3D Model Bank router started.'

if ($Once) {
    Process-Folder -SourceFolder $ToCloud -DestinationFolder $ToCloud -ActionName 'Cloud queue ready'
    Process-Folder -SourceFolder $KeepLocal -DestinationFolder $KeepLocal -ActionName 'Local file ready'
    Write-Log 'One-shot scan complete.'
    exit 0
}

Write-Host ""
Write-Host '3D Model Bank - Local Router' -ForegroundColor Cyan
Write-Host "Watching: $ToCloud"
Write-Host "Watching: $KeepLocal"
Write-Host 'Press Ctrl+C to stop.'
Write-Host ""

$Watcher = New-Object System.IO.FileSystemWatcher
$Watcher.Path = $ToCloud
$Watcher.Filter = '*.*'
$Watcher.IncludeSubdirectories = $false
$Watcher.EnableRaisingEvents = $true

$Action = {
    Start-Sleep -Milliseconds 1000
    $Path = $Event.SourceEventArgs.FullPath
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return }

    $Extension = [IO.Path]::GetExtension($Path).ToLowerInvariant()
    if ($ModelExtensions -notcontains $Extension) {
        Write-Log "Ignored unsupported file: $([IO.Path]::GetFileName($Path))"
        return
    }

    Write-Log "Cloud upload queue detected: $([IO.Path]::GetFileName($Path))"
    # TODO: Upload to Supabase, verify upload, then optionally remove local copy.
}

$EventSubscription = Register-ObjectEvent -InputObject $Watcher -EventName Created -Action $Action

try {
    while ($true) {
        Start-Sleep -Seconds 2
    }
}
finally {
    Unregister-Event -SourceIdentifier $EventSubscription.Name -ErrorAction SilentlyContinue
    $Watcher.Dispose()
    Write-Log '3D Model Bank router stopped.'
}
