# Documentación de los dotfiles de Linux

Guía de la configuración de Linux de este repositorio (CachyOS con Xfce y xfwm4, fish, kitty, rofi, picom y conky; sin barra ni panel).

## Páginas

| Página | Qué encontrarás |
|---|---|
| [Instalación](instalacion.md) | Cómo enlazar los archivos, respaldos, paquetes y cómo agregar archivos nuevos |
| [Atajos de teclado](atajos.md) | Todos los atajos personalizados, por categoría |
| [Panel de Conky](conky.md) | El panel del escritorio: secciones, scripts y cómo cambiar el tamaño |
| [Workspaces](workspaces.md) | Navegación entre workspaces, `sxhkd` y la notificación de estado |
| [Menús y utilidades](menus-y-utilidades.md) | Menú de apagado, Bluetooth, volumen, caffeine, tiling y más |
| [Solución de problemas](solucion-de-problemas.md) | Trampas conocidas y cómo se resolvieron |

## Mapa del repositorio

| Ruta | Contenido |
|---|---|
| `linux/common/{config,home,bin}/` | Compartido por todos los entornos: `~/.config/` (misma ruta relativa), `~/` (por ejemplo `.bashrc`) y `~/.local/bin/` |
| `linux/xfce4/{config,bin}/` | Solo XFCE4 (xfconf, xsettingsd, scripts `xfce-*`) |
| `linux/lxqt/config/` | Solo LXQt (`~/.config/lxqt`: atajos globales, sesión, energía) |
| `linux/hyprland/config/` | Solo Hyprland (`~/.config/hypr`) |
| `linux/system/` | Archivos de sistema (`/etc`); no los enlaza el instalador |
| `linux/packages/` | Listas informativas de paquetes (`pacman` y AUR) |
| `linux/docs/` | Esta documentación |
| `linux/scan-secrets.sh` | Revisa archivos en busca de secretos antes de hacer commit |
| `install-linux.sh` | Instalador de la parte de Linux (en la raíz del repo) |

La parte de Windows (`terminal.ps1`, `scripts/`) está documentada en el `readme.md` de la raíz.

## Convenciones

- Los textos para el usuario van en español neutro; los comentarios de código y los nombres de scripts, en inglés.
- Los archivos sin expansión de `$HOME` llevan `__HOME__` y el instalador los copia con tu ruta real (ver `linux/README.md`).
- Antes de cada commit que agregue archivos, ejecuta `linux/scan-secrets.sh` sobre ellos.
- Los atajos viven en `linux/xfce4/config/xfce4/xfconf/xfce-perchannel-xml/xfce4-keyboard-shortcuts.xml`; no se editan a mano en la máquina sin sincronizar el repo después.
