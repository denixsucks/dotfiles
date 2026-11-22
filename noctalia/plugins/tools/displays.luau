--!nonstrict
local M = {}
local render
local monitors = {}
local selected = nil
local status = "loading..."
local hint = "click a screen, then turn it on/off or move it with the arrows"
local MAP_W = 560

local function lw(m)
  return math.floor(m.w / (m.scale or 1) + 0.5)
end

local function lh(m)
  return math.floor(m.h / (m.scale or 1) + 0.5)
end

local function short(desc)
  local s = string.gsub(desc or "", "^LG Electronics%s*", "")
  s = string.gsub(s, "^Lenovo Group Limited%s*", "")
  return s
end

local function byName(name)
  for _, m in ipairs(monitors) do
    if m.name == name then
      return m
    end
  end
  return nil
end

local function at(col, row, skip)
  for _, m in ipairs(monitors) do
    if m ~= skip and m.col == col and m.row == row then
      return m
    end
  end
  return nil
end

local function bounds()
  local c0, r0, c1, r1 = math.huge, math.huge, -math.huge, -math.huge
  for _, m in ipairs(monitors) do
    c0, r0 = math.min(c0, m.col), math.min(r0, m.row)
    c1, r1 = math.max(c1, m.col), math.max(r1, m.row)
  end
  return c0, r0, c1, r1
end

local function normalize()
  local c0, r0 = bounds()
  for _, m in ipairs(monitors) do
    m.col -= c0
    m.row -= r0
  end
end

local function onCount()
  local n = 0
  for _, m in ipairs(monitors) do
    if m.on then
      n += 1
    end
  end
  return n
end

local function connected()
  local on = {}
  for _, m in ipairs(monitors) do
    if m.on then
      table.insert(on, m)
    end
  end
  if #on <= 1 then
    return true
  end
  local seen, queue = { [on[1]] = true }, { on[1] }
  while #queue > 0 do
    local m = table.remove(queue)
    for _, o in ipairs(on) do
      if not seen[o] and math.abs(o.col - m.col) + math.abs(o.row - m.row) == 1 then
        seen[o] = true
        table.insert(queue, o)
      end
    end
  end
  for _, o in ipairs(on) do
    if not seen[o] then
      return false
    end
  end
  return true
end

local function load()
  noctalia.runAsync("~/.local/bin/monitors json", function(result)
    local data = noctalia.json.decode(result.stdout or "")
    if type(data) ~= "table" or #data == 0 then
      status = "couldn't read the monitors"
      render()
      return
    end
    for _, m in ipairs(data) do
      m.col = math.floor(m.x / lw(m) + 0.5)
      m.row = math.floor(m.y / lh(m) + 0.5)
    end
    table.sort(data, function(a, b) return a.row < b.row or (a.row == b.row and a.col < b.col) end)
    monitors = data
    normalize()
    selected = monitors[1].name
    status = hint
    render()
  end)
end

local function toggle()
  local m = byName(selected)
  if m == nil then
    return
  end
  if m.on and onCount() <= 1 then
    status = "at least one screen has to stay on"
  else
    m.on = not m.on
    status = hint
  end
  render()
end

local function move(dc, dr)
  local m = byName(selected)
  if m == nil then
    return
  end
  local col, row = m.col + dc, m.row + dr
  local other = at(col, row, m)
  if other then
    other.col, other.row = m.col, m.row
  end
  m.col, m.row = col, row
  normalize()
  status = hint
  render()
end

local function apply()
  if not connected() then
    status = "screens that are on have to touch, or the cursor can't cross"
    render()
    return
  end
  local x0, y0 = math.huge, math.huge
  for _, m in ipairs(monitors) do
    if m.on then
      x0 = math.min(x0, m.col * lw(m))
      y0 = math.min(y0, m.row * lh(m))
    end
  end
  local parts = {}
  for _, m in ipairs(monitors) do
    table.insert(parts, string.format("%s:%d:%d:%d", m.name, m.on and 1 or 0, m.col * lw(m) - x0, m.row * lh(m) - y0))
  end
  noctalia.runAsync("~/.local/bin/monitors set " .. table.concat(parts, " "))
  panel.close()
end

local function screen(m, w, h)
  local on, sel = m.on, m.name == selected
  return ui.column({
    key = "screen-" .. m.name,
    width = w,
    height = h,
    radius = 10,
    padding = 6,
    gap = 2,
    align = "center",
    justify = "center",
    fill = on and "primary/0.18" or "surface_container/0.3",
    border = sel and "primary" or (on and "primary/0.4" or "outline_variant"),
    borderWidth = sel and 3 or 1,
    onClick = function()
      selected = m.name
      status = hint
      render()
    end,
  }, {
    ui.label({ text = short(m.desc) ~= "" and short(m.desc) or m.name, fontWeight = "bold", color = on and "on_surface" or "outline", textAlign = "center" }),
    ui.label({ text = on and string.format("%d Hz", math.floor(m.hz + 0.5)) or "off", fontSize = 12, color = on and "on_surface_variant" or "outline" }),
  })
end

local function map()
  local c0, r0, c1, r1 = bounds()
  local cols, rows = c1 - c0 + 1, r1 - r0 + 1
  local w = math.min(170, math.floor((MAP_W - (cols - 1) * 6) / cols))
  local h = math.floor(w * 9 / 16)
  local lines = {}
  for row = r0, r1 do
    local cells = {}
    for col = c0, c1 do
      local m = at(col, row)
      if m then
        table.insert(cells, screen(m, w, h))
      else
        table.insert(cells, ui.spacer({ key = string.format("gap-%d-%d", col, row), width = w, height = h }))
      end
    end
    table.insert(lines, ui.row({ key = "row-" .. row, gap = 6, justify = "center" }, cells))
  end
  return ui.column({ gap = 6, align = "center", justify = "center", flexGrow = 1 }, lines)
end

local function controls()
  local m = byName(selected)
  if m == nil then
    return ui.spacer({ height = 1 })
  end
  return ui.row({ gap = 8, align = "center", justify = "center" }, {
    ui.label({ text = m.name, fontWeight = "bold", color = "on_surface" }),
    ui.button({ text = m.on and "Turn off" or "Turn on", glyph = "power", variant = m.on and "default" or "primary", onClick = toggle }),
    ui.button({ glyph = "arrow-left", tooltip = "move left", onClick = function() move(-1, 0) end }),
    ui.button({ glyph = "arrow-right", tooltip = "move right", onClick = function() move(1, 0) end }),
    ui.button({ glyph = "arrow-up", tooltip = "move up", onClick = function() move(0, -1) end }),
    ui.button({ glyph = "arrow-down", tooltip = "move down", onClick = function() move(0, 1) end }),
  })
end

function M.view()
  return ui.column({ flexGrow = 1, gap = 14 }, {
    map(),
    controls(),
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
  selected = nil
  status = "loading..."
  load()
end

return M
