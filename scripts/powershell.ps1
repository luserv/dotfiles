# Instalación portable de PowerShell (sin admin): se descarga el .zip oficial,
# se extrae a %LOCALAPPDATA%\Programs\PowerShell y se agrega al PATH del usuario.
function Get-PowerShellInstallDir {
    "$env:LOCALAPPDATA\Programs\PowerShell"
}

function Install-PowerShell {
    $installDir = Get-PowerShellInstallDir
    if (!(Test-Path $installDir)) { New-Item -ItemType Directory -Path $installDir -Force | Out-Null }

    Write-Host "Descargando PowerShell desde GitHub..." -ForegroundColor Cyan
    $api = Invoke-RestMethod "https://api.github.com/repos/PowerShell/PowerShell/releases/latest"
    $asset = $api.assets | Where-Object { $_.name -match 'win-x64\.zip$' } | Select-Object -First 1
    if (-not $asset) { Write-Host "No se pudo obtener la URL del paquete." -ForegroundColor Red; return }

    $zip = Join-Path $env:TEMP $asset.name
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip
    Write-Host "Extrayendo en $installDir..." -ForegroundColor Cyan
    Expand-Archive -Path $zip -DestinationPath $installDir -Force
    Remove-Item $zip -Force

    # Agregar al PATH del usuario si no está ya
    $userPath = [System.Environment]::GetEnvironmentVariable("PATH", "User")
    if ($userPath -notlike "*$installDir*") {
        [System.Environment]::SetEnvironmentVariable("PATH", "$userPath;$installDir", "User")
    }
    $env:PATH = "$env:PATH;$installDir"
    Write-Host "PowerShell instalado en $installDir. Reinicia la terminal si es necesario." -ForegroundColor Green
}

function Remove-PowerShell {
    $installDir = Get-PowerShellInstallDir
    if (Test-Path $installDir) {
        Remove-Item $installDir -Recurse -Force
        Write-Host "PowerShell removido de $installDir." -ForegroundColor Yellow
    } else {
        Write-Host "No se encontró instalación local de PowerShell." -ForegroundColor Yellow
    }
    # Limpiar el PATH del usuario
    $userPath = [System.Environment]::GetEnvironmentVariable("PATH", "User")
    if ($userPath -like "*$installDir*") {
        $newPath = ($userPath -split ';' | Where-Object { $_ -and $_ -ne $installDir }) -join ';'
        [System.Environment]::SetEnvironmentVariable("PATH", $newPath, "User")
    }
}
