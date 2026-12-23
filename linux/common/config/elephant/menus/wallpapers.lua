-- Fondos de pantalla para Walker: miniatura como icono y la imagen completa
-- como vista previa. Lo abre wallpaper-picker, que crea antes las miniaturas.
Name = "wallpapers"
NamePretty = "Fondos"
Icon = "preferences-desktop-wallpaper"

local home = os.getenv("HOME")
local dir = os.getenv("WALLPAPER_DIR") or (home .. "/.cache/serpantinum-wallpapers/images")
local thumbs = home .. "/.cache/wallpaper-thumbs"

local function q(s) return "'" .. s:gsub("'", "'\\''") .. "'" end

function GetEntries()
  local entries = {}
  local handle = io.popen("find " .. q(dir) .. " -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | sort")
  if not handle then return entries end
  for path in handle:lines() do
    local name = path:match("([^/]+)%.[^./]+$") or path
    table.insert(entries, {
      Text = name,
      Value = path,
      Icon = thumbs .. "/" .. name .. ".jpg",
      Preview = path,
      PreviewType = "file",
      Actions = { set = "lua:Set" },
    })
  end
  handle:close()
  return entries
end

function Set(value)
  os.execute("setsid -f " .. q(home .. "/.local/bin/wallpaper-picker") .. " --set " .. q(value) .. " >/dev/null 2>&1")
end
