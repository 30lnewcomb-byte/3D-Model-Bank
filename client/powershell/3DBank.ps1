# 3D Model Bank - Local Router
# Watches the local 3D Model Bank folders and safely routes model files.
# Cloud upload/download is intentionally not implemented here yet.

[CmdletBinding()]
param(
    [switch]$Once
)

$ErrorActionPreference = 'Stop'

$Root = Join-Path $env:USERPROFILE '3D Model Bank'
$ToCloud = Join-Path $Root 'To Cloud'
$FromCloud = Join-Path $Root 'From Cloud'
$Errors = Join-Path $Root 'Errors'
$LogFile = Join-Path $Root 'router.log'

$ModelExtensions = @(
    '.stl', '.3mf', '.obj', '.step', '.stp', '.gcode', '.amf',
    '.ply', '.off', '.glb', '.gltf', '.blend', '.fbx'
)

function Initialize-Folders {
    foreach ($Folder in @($Root, $ToCloud, $FromCloud, $Errors)) {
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

function Test-ModelFile {
    param([System.IO.FileInfo]$File)
    return $ModelExtensions -contains $File.Extension.ToLowerInvariant()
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

function Wait-ForFileReady {
    param([string]$Path)

    for ($Attempt = 1; $Attempt -le 20; $Attempt++) {
        try {
            $Stream = [System.IO.File]::Open($Path, 'Open', 'Read', 'Read')
            $Stream.Dispose()
            return $true
        }
        catch {
            Start-Sleep -Milliseconds 500
        }
    }

    return $false
}

function Inspect-Model {
    param([System.IO.FileInfo]$File)

    [PSCustomObject]@{
        Name = $File.Name
        Type = $File.Extension.TrimStart('.').ToUpperInvariant()
        SizeMB = [Math]::Round($File.Length / 1MB, 2)
        Path = $File.FullName
    }
}

function Process-CloudQueue {
    $Files = Get-ChildItem -LiteralPath $ToCloud -File -ErrorAction SilentlyContinue

    foreach ($File in $Files) {
        if (-not (Test-ModelFile $File)) {
            Write-Log "Ignored unsupported file: $($File.Name)"
            continue
        }

        if (-not (Wait-ForFileReady -Path $File.FullName)) {
            Write-Log "ERROR: File was not ready after waiting: $($File.Name)"
            continue
        }

        $Info = Inspect-Model $File
        Write-Log "Detected model: $($Info.Name) | Type=$($Info.Type) | Size=$($Info.SizeMB) MB"
        Write-Log "Status: READY FOR CLOUD"
        Write-Log "No local file was deleted or moved."
    }
}

Initialize-Folders
Write-Log '3D Model Bank router started.'

if ($Once) {
    Process-CloudQueue
    Write-Log 'One-shot scan complete.'
    exit 0
}

Write-Host ''
Write-Host '========================================' -ForegroundColor Cyan
Write-Host '        3D MODEL BANK ROUTER' -ForegroundColor Cyan
Write-Host '========================================' -ForegroundColor Cyan
Write-Host "To Cloud:   $ToCloud"
Write-Host "From Cloud: $FromCloud"
Write-Host "Errors:     $Errors"
Write-Host 'Watching for new 3D model files...'
Write-Host 'Press Ctrl+C to stop.'
Write-Host ''

# Process anything already waiting when the router starts.
Process-CloudQueue

$Watcher = New-Object System.IO.FileSystemWatcher
$Watcher.Path = $ToCloud
$Watcher.Filter = '*.*'
$Watcher.IncludeSubdirectories = $false
$Watcher.NotifyFilter = [IO.NotifyFilters]'FileName, LastWrite, Size'
$Watcher.EnableRaisingEvents = $true

$Action = {
    $Path = $Event.SourceEventArgs.FullPath
    $Name = [IO.Path]::GetFileName($Path)

    Start-Sleep -Milliseconds 1000

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return
    }

    $File = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
    if ($null -eq $File) {
        return
    }

    if (-not (Test-ModelFile $File)) {
        Write-Log "Ignored unsupported file: $Name"
        return
    }

    if (-not (Wait-ForFileReady -Path $Path)) {
        Write-Log "ERROR: File was not ready after waiting: $Name"
        return
    }

    $Info = Inspect-Model $File
    Write-Log "Detected model: $($Info.Name) | Type=$($Info.Type) | Size=$($Info.SizeMB) MB"
    Write-Log "Status: READY FOR CLOUD"
    Write-Log "No local file was deleted or moved."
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
