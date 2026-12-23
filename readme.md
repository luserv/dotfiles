# dotfiles

Configuración personal para **Windows 11** (entorno de terminal) y **Linux** (CachyOS con LXQt, XFCE y Hyprland).

## Instalación rápida

**Windows 11** (PowerShell, sin permisos de Administrador):

```powershell
irm "https://raw.githubusercontent.com/luserv/w11dotfiles/main/terminal.ps1" | iex
```

**Linux: CachyOS/Arch recién instalado** (instala LXQt + Openbox y la alternativa Wayland, enlaza la configuración y activa SDDM):

```bash
curl -fsSL https://raw.githubusercontent.com/luserv/dotfiles/main/install-lxqt.sh | bash
```

Entra por autologin en **LXQt** (X11, Openbox). La alternativa Wayland es la sesión **LXQt (Wayland)**, con labwc; se elige en SDDM. En ella no arrancan picom, plank, greenclip, sxhkd ni los scripts de `xdotool` (`NotShowIn=labwc`), y el portapapeles usa el proveedor `clipboard` de Elephant.

**Linux: solo enlazar la configuración** en un sistema ya montado (enlaza en `$HOME`; empieza con `--dry-run` para ver qué haría):

```bash
git clone https://github.com/luserv/dotfiles.git
cd dotfiles
./install-linux.sh --dry-run
./install-linux.sh             # o: ./install-linux.sh --env lxqt
```

Detalles de Linux (entornos, atajos, herramientas): [linux/README.md](linux/README.md).

## Windows 11

Configuración automatizada del entorno de terminal para Windows 11.

### Requisitos

- Windows 11
- No requiere permisos de Administrador; todo se instala a nivel de usuario
- Conexión a internet (los componentes se descargan desde GitHub)

### Instalación

1. Abre PowerShell
2. Ejecuta:

```powershell
irm "https://raw.githubusercontent.com/luserv/w11dotfiles/main/terminal.ps1" | iex
```

### Componentes

| Componente | Descripción |
|---|---|
| **PowerShell** | Instala PowerShell 7+ portable (descarga el .zip oficial y lo agrega al PATH del usuario) |
| **Oh My Posh** | Prompt personalizado con el tema `amro` por defecto. Incluye todos los temas oficiales |
| **Terminal Icons** | Iconos en el explorador de archivos de la terminal |
| **Fuentes** | Hack Nerd Font (Regular, Bold, Italic, Mono, Propo) |

### Uso

El script muestra un menú interactivo con el estado actual de cada componente:

```
Selecciona una opción:
[1] PowerShell - ✓ instalado
[2] Oh My Posh - ✗ no instalado
[3] Terminal Icons - ✗ no instalado
[4] Fuentes - ✗ no instalado
[5] Todo
[0] Salir
```

Para cada componente se puede **instalar**, **remover** o **reinstalar**.
