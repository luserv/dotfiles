Name = "greenclip"
NamePretty = "Portapapeles"
Icon = "edit-paste"
-- Orden de greenclip (lo mas reciente primero); Elephant ordena alfabeticamente por defecto.
FixedOrder = true

local cache = "/tmp/greenclip"

function GetEntries()
  local entries = {}
  local handle = io.popen("greenclip print")
  if not handle then return entries end
  for line in handle:lines() do
    local e = { Text = line, Value = line, Actions = { copy = "lua:Copy" } }
    -- "image/png  <id>" o "image/png <app> <id>" (greenclip anade la app de origen).
    local id = line:match("^image/%a+%s.-(%-?%d+)$")
    if id then
      local path = cache .. "/" .. id .. ".png"
      local f = io.open(path, "r")
      if f then
        f:close()
        e.Text = "Imagen"
        e.Icon = path
        e.Preview = path
        e.PreviewType = "file"
      else
        -- La cache de imagenes vive en /tmp y se borra al reiniciar.
        e.Text = "Imagen (ya no disponible)"
      end
    end
    table.insert(entries, e)
  end
  handle:close()
  return entries
end

function Copy(value)
  local q = "'" .. value:gsub("'", "'\\''") .. "'"
  os.execute("setsid -f greenclip print " .. q .. " >/dev/null 2>&1")
end
