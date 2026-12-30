# scripting

param(
    [switch]$up,        # Update Local Path
    [switch]$python,    # Install Python
    [switch]$sysinfo,   # Show System Info
    [switch]$files,     # List Files
    [switch]$date,      # Show Date and Time
    [switch]$ep    # Create Profile File
)


function Update-LocalPath {
    Clear-Host
    Write-Host "Scanning for programs in `$env:LOCALAPPDATA\Programs`..." -ForegroundColor Cyan

    $programsRoot = Join-Path $env:LOCALAPPDATA "Programs"
    if (-not (Test-Path $programsRoot)) {
        Write-Host "No 'Programs' folder found at $programsRoot" -ForegroundColor Red
        return
    }

    $exePaths = @()
    Get-ChildItem -Path $programsRoot -Directory | ForEach-Object {
        $subDir = $_.FullName
        $exeDirs = Get-ChildItem -Path $subDir -Recurse -Include *.exe -File -ErrorAction SilentlyContinue |
                   Select-Object -ExpandProperty DirectoryName -Unique
        $exePaths += $exeDirs
    }

    $exePaths = $exePaths | Sort-Object -Unique
    if ($exePaths.Count -eq 0) {
        Write-Host "No .exe files found in subdirectories." -ForegroundColor Yellow
        return
    }

    # Ensure profile directory and file exist
    $profileDir = Split-Path -Parent $PROFILE
    if (-not (Test-Path $profileDir)) {
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }

    $pathsFile = Join-Path $profileDir "paths.ps1"
    $profileFile = $PROFILE

    # Write paths to paths.ps1
    $pathLines = $exePaths | ForEach-Object { "if (`$env:Path -notlike '*$_*') {`$env:Path += ';$_'}" }
    Set-Content -Path $pathsFile -Value $pathLines -Encoding UTF8

# Ensure profile imports paths.ps1
if (-not (Test-Path $profileFile)) {
    "`n. `"$pathsFile`"" | Set-Content -Path $profileFile -Encoding UTF8
} elseif (-not (Select-String -Path $profileFile -Pattern $pathsFile -SimpleMatch)) {
    "`n. `"$pathsFile`"" | Add-Content -Path $profileFile -Encoding UTF8
}


	Write-Host "Paths added to paths.ps1 and imported into your PowerShell profile." -ForegroundColor Green
	write-host "!!! Restart Powershell To Apply Changes !!!" -Foregroundcolor red

}


function Install-Python {
    Clear-Host
    $pythonUrl = "https://www.python.org/ftp/python/3.14.0/python-3.14.0-amd64.exe"
    $tempPath = Join-Path $env:TEMP "python-installer.exe"
    $installDir = Join-Path $env:LOCALAPPDATA "Programs\Python314"

    Write-Host "Downloading Python installer..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $pythonUrl -OutFile $tempPath

    Write-Host "Running Python installer (current user only)..." -ForegroundColor Cyan
    Start-Process -FilePath $tempPath `
        -ArgumentList "InstallAllUsers=0 PrependPath=1 TargetDir=`"$installDir`"" `
        -Wait

    Write-Host "Python installation complete at $installDir" -ForegroundColor Green
}


# Example helper functions
function Show-DateTime {
    Write-Host "Current Date and Time:" -ForegroundColor Yellow
    Get-Date
}


function Show-SystemInfo {
    Write-Host "System Information:" -ForegroundColor Yellow
    Get-ComputerInfo | Select-Object OSName, OSVersion, CsSystemType, CsTotalPhysicalMemory
}


function Ensure-Profile {
    # Get the profile path
    $profilePath = $PROFILE
    $profileDir  = Split-Path $profilePath

    # Check if directory exists, if not create it
    if (-not (Test-Path $profileDir)) {
        Write-Verbose "Creating directory: $profileDir"
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }

    # Check if profile file exists, if not create it
    if (-not (Test-Path $profilePath)) {
        Write-Verbose "Creating profile file: $profilePath"
        New-Item -ItemType File -Path $profilePath -Force | Out-Null
    }

    Write-Output "Profile is ready at: $profilePath"
}



# ==========================
# Main logic based on params
# ==========================


if ($up)       { Update-LocalPath }
elseif ($python) { Install-Python }
elseif ($sysinfo) { Show-SystemInfo }
elseif ($files)   { Show-Files }
elseif ($date)    { Show-DateTime }
elseif ($ep) { Ensure-Profile }
else {
    Write-Host "No valid parameter provided:" -Foregroundcolor Red
    Write-Host "	-up       Update Local Path" -Foregroundcolor Green
    Write-Host "	-python   Install Python" -Foregroundcolor Green
    Write-Host "	-sysinfo  Show System Info" -Foregroundcolor Green
    Write-Host "	-date     Show Date and Time" -Foregroundcolor Green
    Write-Host "	-ep 	  Create Profile File" -Foregroundcolor Green
}



