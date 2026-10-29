--!nonstrict
local DRAG = "display"
local monitors = {}
local status = "loading..."
local hint = "drag a grip to reorder, click a screen to turn it on or off"

local function enabled()
  local n = 0
  for _, m in ipairs(monitors) do
    if m.on then
      n += 1
    end
  end
  return n
end

local function indexOf(name)
  for i, m in ipairs(monitors) do
    if m.name == name then
      return i
    end
  end
  return nil
end

local function short(desc)
  local s = string.gsub(desc or "", "^LG Electronics%s*", "")
  s = string.gsub(s, "^Lenovo Group Limited%s*", "")
  return s
end

local function load()
  noctalia.runAsync("~/.local/bin/monitors json", function(result)
    local data = noctalia.json.decode(result.stdout or "")
    if type(data) ~= "table" then
      status = "couldn't read the monitors"
      render()
      return
    end
    table.sort(data, function(a, b) return a.x < b.x end)
    monitors = data
    status = hint
    render()
  end)
end

local function toggle(i)
  local m = monitors[i]
  if m.on and enabled() <= 1 then
    status = "at least one screen has to stay on"
  else
    m.on = not m.on
    status = hint
  end
  render()
end

function onDropped(payload, value)
  local from = indexOf(payload)
  local to = tonumber(value)
  if from == nil or to == nil then
    return
  end
  local m = table.remove(monitors, from)
  if from < to then
    to -= 1
  end
  to = math.max(1, math.min(to, #monitors + 1))
  table.insert(monitors, to, m)
  render()
end

local function apply()
  local x = 0
  local parts = {}
  for _, m in ipairs(monitors) do
    table.insert(parts, string.format("%s:%d:%d:0", m.name, m.on and 1 or 0, x))
    if m.on then
      x += m.w
    end
  end
  noctalia.runAsync("~/.local/bin/monitors set " .. table.concat(parts, " "))
  panel.close()
end

local function gap(i)
  return ui.dropZone({
    key = "gap-" .. i,
    accepts = { DRAG },
    value = tostring(i),
    onDrop = "onDropped",
    width = 6,
    radius = 6,
    expandOnDrag = true,
    hitSlop = 48,
  })
end

local function card(i, m)
  local on = m.on
  return ui.column({
    key = "card-" .. m.name,
    gap = 6,
    padding = 14,
    radius = 14,
    align = "center",
    width = 210,
    fill = on and "primary/0.16" or "surface_container/0.25",
    border = on and "primary" or "outline_variant",
    borderWidth = 2,
    onClick = function() toggle(i) end,
  }, {
    ui.dragSource({
      key = "grip-" .. m.name,
      dragType = DRAG,
      payload = m.name,
      previewAncestor = 1,
      liftFromLayout = true,
      width = 48,
      height = 20,
      align = "center",
      justify = "center",
      tooltip = "drag to move",
    }, {
      ui.glyph({ name = "grip-horizontal", size = 16, color = "on_surface_variant" }),
    }),
    ui.glyph({ name = "device-desktop", size = 44, color = on and "primary" or "outline" }),
    ui.label({ text = m.name, fontWeight = "bold", color = "on_surface" }),
    ui.label({ text = short(m.desc), fontSize = 12, color = "on_surface_variant" }),
    ui.label({ text = on and string.format("%d×%d", m.w, m.h) or "off", fontSize = 12, color = on and "on_surface_variant" or "outline" }),
  })
end

function render()
  local row = {}
  for i, m in ipairs(monitors) do
    table.insert(row, gap(i))
    table.insert(row, card(i, m))
  end
  table.insert(row, gap(#monitors + 1))

  panel.render(ui.column({ flexGrow = 1, gap = 14 }, {
    ui.row({ align = "center", gap = 8 }, {
      ui.glyph({ name = "device-desktop", size = 18, color = "primary" }),
      ui.label({ text = "Displays", fontSize = 16, fontWeight = "bold", color = "on_surface", flexGrow = 1 }),
      ui.button({ glyph = "close", onClick = function() panel.close() end }),
    }),
    ui.row({ gap = 4, align = "stretch", justify = "center", flexGrow = 1 }, row),
    ui.label({ text = status, fontSize = 12, color = "on_surface_variant", textAlign = "center" }),
    ui.row({ gap = 8, justify = "end" }, {
      ui.button({ text = "Cancel", onClick = function() panel.close() end }),
      ui.button({ text = "Apply", variant = "primary", onClick = apply }),
    }),
  }))
end

function onOpen(_context)
  monitors = {}
  status = "loading..."
  render()
  load()
end
