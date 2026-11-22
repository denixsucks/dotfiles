--!nonstrict
local M = {}
local render
local DRAG = "display"
local monitors = {}
local status = "loading..."
local hint = "drag a grip to reorder, click a screen to turn it on or off, use the button under it to stack it"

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

local function byName(name)
  local i = indexOf(name)
  return i and monitors[i] or nil
end

local function short(desc)
  local s = string.gsub(desc or "", "^LG Electronics%s*", "")
  s = string.gsub(s, "^Lenovo Group Limited%s*", "")
  return s
end

local function lw(m)
  return math.floor(m.w / (m.scale or 1) + 0.5)
end

local function lh(m)
  return math.floor(m.h / (m.scale or 1) + 0.5)
end

local function parse(place)
  return string.match(place or "", "^(%a+):(.+)$")
end

local function infer()
  for _, m in ipairs(monitors) do
    m.place = "row"
    if m.y ~= 0 then
      for _, o in ipairs(monitors) do
        if o ~= m and o.x == m.x then
          if o.y + lh(o) == m.y then
            m.place = "below:" .. o.name
          elseif m.y + lh(m) == o.y then
            m.place = "above:" .. o.name
          end
        end
      end
    end
  end
end

local function placeLabel(place)
  local dir, name = parse(place)
  if dir == nil then
    return "In row"
  end
  return (dir == "below" and "Below " or "Above ") .. name
end

local function cycle(i)
  local m = monitors[i]
  local options = { "row" }
  for _, o in ipairs(monitors) do
    if o ~= m then
      table.insert(options, "below:" .. o.name)
      table.insert(options, "above:" .. o.name)
    end
  end
  local next = 1
  for k, p in ipairs(options) do
    if p == m.place then
      next = k % #options + 1
    end
  end
  m.place = options[next]
  status = hint
  render()
end

local function load()
  noctalia.runAsync("~/.local/bin/monitors json", function(result)
    local data = noctalia.json.decode(result.stdout or "")
    if type(data) ~= "table" then
      status = "couldn't read the monitors"
      render()
      return
    end
    table.sort(data, function(a, b) return a.x < b.x or (a.x == b.x and a.y < b.y) end)
    monitors = data
    infer()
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

function M.onDropped(payload, value)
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

local function layout()
  local pos = {}
  local x = 0
  local function placeInRow(m)
    pos[m.name] = { x = x, y = 0 }
    if m.on then
      x += lw(m)
    end
  end
  for _, m in ipairs(monitors) do
    if parse(m.place) == nil then
      placeInRow(m)
    end
  end
  for _ = 1, #monitors do
    for _, m in ipairs(monitors) do
      if pos[m.name] == nil then
        local dir, name = parse(m.place)
        local target = byName(name)
        local at = pos[name]
        if target and target.on and at then
          pos[m.name] = { x = at.x, y = dir == "below" and at.y + lh(target) or at.y - lh(m) }
        end
      end
    end
  end
  for _, m in ipairs(monitors) do
    if pos[m.name] == nil then
      placeInRow(m)
    end
  end
  return pos
end

local function apply()
  local pos = layout()
  local parts = {}
  for _, m in ipairs(monitors) do
    local p = pos[m.name]
    table.insert(parts, string.format("%s:%d:%d:%d", m.name, m.on and 1 or 0, p.x, p.y))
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
  return ui.column({ key = "slot-" .. m.name, gap = 6, align = "center" }, {
    ui.column({
      key = "card-" .. m.name,
      gap = 6,
      padding = 12,
      radius = 14,
      align = "center",
      width = 160,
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
      ui.glyph({ name = "device-desktop", size = 40, color = on and "primary" or "outline" }),
      ui.label({ text = m.name, fontWeight = "bold", color = "on_surface" }),
      ui.label({ text = short(m.desc), fontSize = 12, color = "on_surface_variant" }),
      ui.label({ text = on and string.format("%d×%d @ %d Hz", m.w, m.h, math.floor(m.hz + 0.5)) or "off", fontSize = 12, color = on and "on_surface_variant" or "outline" }),
    }),
    ui.button({ key = "place-" .. m.name, text = placeLabel(m.place), glyph = "arrows-move", onClick = function() cycle(i) end }),
  })
end

function M.view()
  local row = {}
  for i, m in ipairs(monitors) do
    table.insert(row, gap(i))
    table.insert(row, card(i, m))
  end
  table.insert(row, gap(#monitors + 1))

  return ui.column({ flexGrow = 1, gap = 14 }, {
    ui.row({ gap = 4, align = "stretch", justify = "center", flexGrow = 1 }, row),
    ui.label({ text = status, fontSize = 12, color = "on_surface_variant", textAlign = "center" }),
    ui.row({ gap = 8, justify = "end" }, {
      ui.button({ text = "Cancel", onClick = function() panel.close() end }),
      ui.button({ text = "Apply", variant = "primary", onClick = apply }),
    }),
  })
end

function M.open(rerender)
  render = rerender
  monitors = {}
  status = "loading..."
  load()
end

return M
