param(
    [ValidateSet('PowerShell','OhMyPosh','TerminalIcons','Fonts','All','Menu')]
    [string]$Only = 'Menu'
)
# Todos los componentes se instalan a nivel de usuario; no se requieren permisos
# de Administrador. Si la sesión es elevada, igual funciona.

# ── PowerShell ────────────────────────────────────────────────────────────────
# Instalación portable (sin admin): se descarga el .zip oficial, se extrae a
# %LOCALAPPDATA%\Programs\PowerShell y se agrega al PATH del usuario.
$script:PowerShellInstallDir = "$env:LOCALAPPDATA\Programs\PowerShell"

function Install-PowerShell {
    $installDir = $script:PowerShellInstallDir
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
    $installDir = $script:PowerShellInstallDir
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

# ── Oh My Posh ────────────────────────────────────────────────────────────────
function Install-OhMyPosh {
    $installDir = "$env:LOCALAPPDATA\Programs\oh-my-posh"
    $binPath = "$installDir\bin"
    $themesPath = "$installDir\themes"
    if (!(Test-Path $binPath)) { New-Item -ItemType Directory -Path $binPath -Force }
    if (!(Test-Path $themesPath)) { New-Item -ItemType Directory -Path $themesPath -Force }
    if (!(Test-Path "$binPath\oh-my-posh.exe")) {
        Write-Host "Re-descargando ejecutable..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri "https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download/posh-windows-amd64.exe" -OutFile "$binPath\oh-my-posh.exe"
    }
    Write-Host "--- Descargando todos los temas oficiales ---" -ForegroundColor Cyan
    $themesUrl = "https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download/themes.zip"
    Invoke-WebRequest -Uri $themesUrl -OutFile "$themesPath\themes.zip"
    Expand-Archive -Path "$themesPath\themes.zip" -DestinationPath $themesPath -Force
    Remove-Item "$themesPath\themes.zip"
    [System.Environment]::SetEnvironmentVariable("POSH_THEMES_PATH", $themesPath, "User")
    $env:POSH_THEMES_PATH = $themesPath
    # Agregar bin al PATH del usuario si no está ya
    $userPath = [System.Environment]::GetEnvironmentVariable("PATH", "User")
    if ($userPath -notlike "*$binPath*") {
        [System.Environment]::SetEnvironmentVariable("PATH", "$userPath;$binPath", "User")
    }
    $env:PATH = "$env:PATH;$binPath"
    Write-Host "--- Actualizando perfil ---" -ForegroundColor Cyan
    $profileContent = @"
# Variable de temas
`$env:POSH_THEMES_PATH = '$themesPath'

# Inicialización de Oh My Posh (Usando tema Amro por defecto)
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "`$env:POSH_THEMES_PATH\amro.omp.json" | Invoke-Expression
}

# Iconos de Terminal
if (Get-Module -ListAvailable Terminal-Icons) {
    Import-Module Terminal-Icons
}
"@
    $profileDir = Split-Path $PROFILE -Parent
    if (!(Test-Path $profileDir)) { New-Item -ItemType Directory -Path $profileDir -Force | Out-Null }
    Set-Content -Path $PROFILE -Value $profileContent
    Write-Host "`n[!] PROCESO COMPLETADO." -ForegroundColor Green
    Write-Host "Para verificar los temas instalados, escribe: Get-ChildItem `$env:POSH_THEMES_PATH" -ForegroundColor Yellow
}

function Remove-OhMyPosh {
    $installDir = "$env:LOCALAPPDATA\Programs\oh-my-posh"
    if (Test-Path $installDir) {
        Remove-Item $installDir -Recurse -Force
        Write-Host "Oh My Posh removido del directorio local." -ForegroundColor Yellow
    } else {
        Write-Host "No se encontró instalación local de Oh My Posh." -ForegroundColor Yellow
    }
}

# ── Terminal Icons ────────────────────────────────────────────────────────────
function Install-TerminalIcons {
    if (!(Get-Command Install-Module -ErrorAction SilentlyContinue)) {
        Write-Host "PowerShellGet no está disponible. No se puede instalar Terminal-Icons automáticamente." -ForegroundColor Yellow
        return
    }
    # Instalar NuGet sin prompt interactivo
    if (!(Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue | Where-Object { $_.Version -ge '2.8.5.201' })) {
        Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser | Out-Null
    }
    # Habilitar ejecución de scripts para el usuario actual si está bloqueada
    $policy = Get-ExecutionPolicy -Scope CurrentUser
    if ($policy -eq 'Undefined' -or $policy -eq 'Restricted') {
        Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    }
    if (!(Get-Module -ListAvailable -Name Terminal-Icons)) {
        try { Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue } catch {}
        Install-Module Terminal-Icons -Scope CurrentUser -Force -AllowClobber -Repository PSGallery -Confirm:$false
    }
    Import-Module Terminal-Icons -ErrorAction SilentlyContinue
}

function Remove-TerminalIcons {
    if (Get-Module -ListAvailable -Name Terminal-Icons) {
        Uninstall-Module Terminal-Icons -AllVersions -Force -ErrorAction SilentlyContinue
        Write-Host "Terminal-Icons desinstalado." -ForegroundColor Yellow
    } else {
        Write-Host "Terminal-Icons no está instalado." -ForegroundColor Yellow
    }
}

# ── Fonts ─────────────────────────────────────────────────────────────────────
function Get-FontsSourcePath {
    $root = if ($PSScriptRoot) { $PSScriptRoot } else { $PWD.Path }
    Join-Path $root "fonts"
}

function Get-FontsDestPath {
    Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts"
}

$script:HackFontNames = @(
    'HackNerdFont-Regular.ttf','HackNerdFont-Bold.ttf',
    'HackNerdFont-Italic.ttf','HackNerdFont-BoldItalic.ttf',
    'HackNerdFontMono-Regular.ttf','HackNerdFontMono-Bold.ttf',
    'HackNerdFontMono-Italic.ttf','HackNerdFontMono-BoldItalic.ttf',
    'HackNerdFontPropo-Regular.ttf','HackNerdFontPropo-Bold.ttf',
    'HackNerdFontPropo-Italic.ttf','HackNerdFontPropo-BoldItalic.ttf'
)

function Test-FontsInstalled {
    $dst = Get-FontsDestPath
    if (!(Test-Path $dst)) { return $false }
    foreach ($name in $script:HackFontNames) {
        if (Test-Path (Join-Path $dst $name)) { return $true }
    }
    # Fallback: buscar en carpeta local si existe
    $src = Get-FontsSourcePath
    if (Test-Path $src) {
        $files = Get-ChildItem -Path $src -File -Include *.ttf,*.otf -ErrorAction SilentlyContinue
        foreach ($f in $files) {
            if (Test-Path (Join-Path $dst $f.Name)) { return $true }
        }
    }
    return $false
}

function Install-Fonts {
    $dst = Get-FontsDestPath
    if (!(Test-Path $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
    $reg = "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts"

    $src = Get-FontsSourcePath
    if (Test-Path $src) {
        # Instalación desde carpeta local (ejecución directa del .ps1)
        $files = Get-ChildItem -Path $src -File -Include *.ttf,*.otf -ErrorAction SilentlyContinue
    } else {
        # Instalación remota: descargar desde GitHub
        Write-Host "Descargando Hack Nerd Font desde GitHub..." -ForegroundColor Cyan
        $base = "https://raw.githubusercontent.com/luserv/w11dotfiles/main/fonts/Hack"
        $tmp = Join-Path $env:TEMP "HackNerdFont"
        if (!(Test-Path $tmp)) { New-Item -ItemType Directory -Path $tmp -Force | Out-Null }
        foreach ($name in $script:HackFontNames) {
            $out = Join-Path $tmp $name
            Invoke-WebRequest -Uri "$base/$name" -OutFile $out
        }
        $files = Get-ChildItem -Path $tmp -File -Include *.ttf,*.otf
    }

    foreach ($f in $files) {
        Copy-Item -Path $f.FullName -Destination (Join-Path $dst $f.Name) -Force
        $name = "$($f.BaseName) (TrueType)"
        New-ItemProperty -Path $reg -Name $name -Value $f.Name -PropertyType String -Force | Out-Null
    }
    Write-Host "Fuentes instaladas para el usuario actual." -ForegroundColor Green
}

function Remove-Fonts {
    $src = Get-FontsSourcePath
    $dst = Get-FontsDestPath
    $reg = "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts"
    if (!(Test-Path $src)) { return }
    $files = Get-ChildItem -Path $src -File -Include *.ttf, *.otf -ErrorAction SilentlyContinue
    foreach ($f in $files) {
        $suffix = if ($f.Extension -ieq ".ttf") { " (TrueType)" } else { " (OpenType)" }
        $name = "$($f.BaseName)$suffix"
        Remove-ItemProperty -Path $reg -Name $name -ErrorAction SilentlyContinue
        $target = Join-Path $dst $f.Name
        if (Test-Path $target) { Remove-Item $target -Force -ErrorAction SilentlyContinue }
    }
    Write-Host "Fuentes removidas para el usuario actual." -ForegroundColor Yellow
}

# ── Tests ─────────────────────────────────────────────────────────────────────
function Test-PowerShellInstalled {
    $local = Test-Path "$script:PowerShellInstallDir\pwsh.exe"
    $path = [bool](Get-Command pwsh -ErrorAction SilentlyContinue)
    $local -or $path
}
function Test-OhMyPoshInstalled {
    $local = Test-Path "$env:LOCALAPPDATA\Programs\oh-my-posh\bin\oh-my-posh.exe"
    $path = [bool](Get-Command oh-my-posh -ErrorAction SilentlyContinue)
    $local -or $path
}
function Test-TerminalIconsInstalled { [bool](Get-Module -ListAvailable -Name Terminal-Icons) }

# ── Menú ──────────────────────────────────────────────────────────────────────
function Show-Menu {
    while ($true) {
        $psStatus = if (Test-PowerShellInstalled) { "✓ instalado" } else { "✗ no instalado" }
        $ompStatus = if (Test-OhMyPoshInstalled) { "✓ instalado" } else { "✗ no instalado" }
        $tiStatus = if (Test-TerminalIconsInstalled) { "✓ instalado" } else { "✗ no instalado" }
        $fontsStatus = if (Test-FontsInstalled) { "✓ instalado" } else { "✗ no instalado" }
        Write-Host "Selecciona una opción:" -ForegroundColor Cyan
        Write-Host "[1] PowerShell - $psStatus"
        Write-Host "[2] Oh My Posh - $ompStatus"
        Write-Host "[3] Terminal Icons - $tiStatus"
        Write-Host "[4] Fuentes - $fontsStatus"
        Write-Host "[5] Todo"
        Write-Host "[0] Salir"
        $choice = Read-Host "Opción"
        switch ($choice) {
            '1' { return 'PowerShell' }
            '2' { return 'OhMyPosh' }
            '3' { return 'TerminalIcons' }
            '4' { return 'Fonts' }
            '5' { return 'All' }
            '0' { exit }
            default { Write-Host "Opción inválida" -ForegroundColor Yellow }
        }
    }
}

if ($Only -eq 'Menu') { $Only = Show-Menu }

function Prompt-Action {
    param([string]$name,[bool]$installed)
    if ($installed) {
        Write-Host "$name está instalado. Opciones:" -ForegroundColor Cyan
        Write-Host "[S] Saltar"
        Write-Host "[R] Remover"
        Write-Host "[I] Reinstalar"
        $ans = Read-Host "Selecciona S/R/I"
        switch ($ans.ToUpper()) {
            'S' { return 'skip' }
            'R' { return 'remove' }
            'I' { return 'reinstall' }
            default { return 'skip' }
        }
    } else {
        Write-Host "$name no está instalado. Opciones:" -ForegroundColor Cyan
        Write-Host "[I] Instalar"
        Write-Host "[0] Cancelar"
        $ans = Read-Host "Selecciona I/0"
        switch ($ans.ToUpper()) {
            'I' { return 'install' }
            default { return 'skip' }
        }
    }
}

function Handle-Step {
    param([string]$name,[scriptblock]$Install,[scriptblock]$Remove,[scriptblock]$Test)
    $installed = & $Test
    $action = Prompt-Action $name $installed
    switch ($action) {
        'skip'      { }
        'install'   { & $Install }
        'remove'    { & $Remove }
        'reinstall' { & $Remove; & $Install }
    }
}

switch ($Only) {
    'PowerShell'     { Handle-Step 'PowerShell' { Install-PowerShell } { Remove-PowerShell } { Test-PowerShellInstalled } }
    'OhMyPosh'       { Handle-Step 'Oh My Posh' { Install-OhMyPosh } { Remove-OhMyPosh } { Test-OhMyPoshInstalled } }
    'TerminalIcons'  { Handle-Step 'Terminal-Icons' { Install-TerminalIcons } { Remove-TerminalIcons } { Test-TerminalIconsInstalled } }
    'Fonts'          { Handle-Step 'Fuentes' { Install-Fonts } { Remove-Fonts } { Test-FontsInstalled } }
    'All'            {
        Handle-Step 'PowerShell' { Install-PowerShell } { Remove-PowerShell } { Test-PowerShellInstalled }
        Handle-Step 'Oh My Posh' { Install-OhMyPosh } { Remove-OhMyPosh } { Test-OhMyPoshInstalled }
        Handle-Step 'Terminal-Icons' { Install-TerminalIcons } { Remove-TerminalIcons } { Test-TerminalIconsInstalled }
        Handle-Step 'Fuentes' { Install-Fonts } { Remove-Fonts } { Test-FontsInstalled }
    }
}
