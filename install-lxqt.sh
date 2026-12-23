#!/usr/bin/env bash
# Instala LXQt + Openbox con estos dotfiles en un CachyOS/Arch recien instalado.
# Uso (un solo comando, como usuario normal):
#   curl -fsSL https://raw.githubusercontent.com/luserv/dotfiles/main/install-lxqt.sh | bash
set -euo pipefail

REPO_URL="https://github.com/luserv/dotfiles.git"
DEST="${DOTFILES_DIR:-$HOME/dotfiles}"

if [ "$(id -u)" -eq 0 ]; then
  echo "error: no ejecutes este script como root; usa tu usuario normal." >&2
  exit 1
fi

sudo pacman -Syu --needed --noconfirm git

if [ -d "$DEST/.git" ]; then
  git -C "$DEST" pull --ff-only
else
  git clone "$REPO_URL" "$DEST"
fi

sudo pacman -S --needed --noconfirm - < "$DEST/linux/packages/lxqt-openbox.txt"
# Alternativa Wayland: sesion "LXQt (Wayland)" con labwc, elegible en SDDM.
sudo pacman -S --needed --noconfirm - < "$DEST/linux/packages/lxqt-wayland.txt"
# Walker (lanzador y portapapeles): greenclip y Elephant solo estan en AUR. paru viene del repo de CachyOS.
sudo pacman -S --needed --noconfirm paru
paru -S --needed --noconfirm --skipreview greenclip elephant-bin elephant-menus-bin elephant-desktopapplications-bin elephant-clipboard-bin
"$DEST/install-linux.sh" --env lxqt
# labwc: el repo solo trae rc.xml; el resto (autostart con el fondo, menu, tema) sale de LXQt.
cp -rn /usr/share/lxqt/wayland/labwc "$HOME/.config/"
sudo systemctl enable sddm
# Autologin en la sesion LXQt, igual que en el equipo de origen.
sudo mkdir -p /etc/sddm.conf.d
printf '[Autologin]\nUser=%s\nSession=lxqt.desktop\n' "$USER" | sudo tee /etc/sddm.conf.d/autologin.conf >/dev/null
# Tema material-you (sin las fuentes Google Sans; usa Roboto/Inter/sans como respaldo).
sudo cp -rT "$DEST/linux/system/sddm-themes/material-you" /usr/share/sddm/themes/material-you
sudo cp "$DEST/linux/system/sddm.conf.d/z-cachyos-sddm.conf" /etc/sddm.conf.d/

# Limine: arrancar sin esperar en el menu (limine-entry-tool conserva esta linea).
for conf in $(sudo find /boot -maxdepth 4 -name limine.conf 2>/dev/null); do
  if sudo grep -q '^timeout:' "$conf"; then
    sudo sed -i 's/^timeout:.*/timeout: 0/' "$conf"
  else
    sudo sed -i '1i timeout: 0' "$conf"
  fi
done

echo ""
echo "Listo. Reinicia (sudo reboot) y elige la sesion LXQt en SDDM."
