Name = "greenclip"
NamePretty = "Portapapeles"
Icon = "edit-paste"

local cache = "/tmp/greenclip"

function GetEntries()
  local entries = {}
  local handle = io.popen("greenclip print")
  if not handle then return entries end
  for line in handle:lines() do
    local e = { Text = line, Value = line, Actions = { copy = "lua:Copy" } }
    local id = line:match("^image/%a+%s+(-?%d+)$")
    if id then
      local path = cache .. "/" .. id .. ".png"
      e.Text = "Imagen"
      e.Icon = path
      e.Preview = path
      e.PreviewType = "file"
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
