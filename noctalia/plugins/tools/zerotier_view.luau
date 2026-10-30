--!nonstrict
local zt = require("./zerotier.luau")

local M = {}
local render

local node = nil
local networks = {}
local status = "loading..."

local function refresh()
  zt.fetch(function(n, list)
    node = n
    networks = list
    status = n and "" or "ZeroTier is not running"
    render()
  end)
end

local function copy(text, what)
  noctalia.runAsync({ "noctalia", "msg", "clipboard-copy", text })
  status = what .. " copied"
  render()
end

local function leave(id)
  noctalia.runAsync({ "zerotier-cli", "leave", id }, function() refresh() end)
end

local busy = false

function M.onPower()
  if busy then
    return
  end
  busy = true
  local done = function()
    busy = false
    refresh()
  end
  if #networks > 0 then
    status = "turning off..."
    render()
    zt.turnOff(networks, done)
  else
    status = "turning on..."
    render()
    zt.turnOn(done)
  end
end

function M.onJoin(value)
  local id = string.lower(string.gsub(value or "", "%s", ""))
  if not string.match(id, "^%x+$") or #id ~= 16 then
    status = "a network ID is 16 characters (0-9, a-f)"
    render()
    return
  end
  status = "joining " .. id .. "..."
  render()
  noctalia.runAsync({ "zerotier-cli", "join", id }, function() refresh() end)
end

local function networkCard(net)
  local ip = zt.address(net)
  local ok = net.status == "OK"
  local title = net.name ~= "" and net.name or net.id
  local actions = {
    ui.button({ glyph = "external-link", tooltip = "open on my.zerotier.com", onClick = function()
      noctalia.runAsync({ "xdg-open", "https://my.zerotier.com/network/" .. net.id })
    end }),
    ui.button({ glyph = "logout", tooltip = "leave network", onClick = function() leave(net.id) end }),
  }
  if ip then
    table.insert(actions, 1, ui.button({ text = ip, glyph = "copy", tooltip = "copy address", onClick = function() copy(ip, "address") end }))
  end
  return ui.row({
    key = "net-" .. net.id,
    gap = 10,
    align = "center",
    padding = 12,
    radius = 12,
    fill = ok and "primary/0.14" or "surface_container/0.3",
    border = ok and "primary" or "outline_variant",
    borderWidth = 1,
  }, {
    ui.glyph({ name = ok and "world" or "world-off", size = 22, color = ok and "primary" or "outline" }),
    ui.column({ gap = 2, flexGrow = 1 }, {
      ui.label({ text = title, fontWeight = "bold", color = "on_surface" }),
      ui.label({ text = net.id .. "  ·  " .. zt.label(net.status), fontSize = 12, color = ok and "primary" or "on_surface_variant" }),
    }),
    ui.row({ gap = 4 }, actions),
  })
end

function M.view()
  local list = {}
  for _, net in ipairs(networks) do
    table.insert(list, networkCard(net))
  end
  if #list == 0 and node then
    table.insert(list, ui.label({ text = #zt.saved() > 0 and "off - flip the switch to reconnect" or "not in any network yet", color = "on_surface_variant" }))
  end

  return ui.column({ flexGrow = 1, gap = 12 }, {
    ui.row({ align = "center", gap = 8 }, {
      ui.label({ text = node and ("this device: " .. node.address .. (node.online and "  ·  online" or "  ·  offline")) or "", color = "on_surface_variant", flexGrow = 1 }),
      node and ui.button({ text = "copy ID", glyph = "copy", onClick = function() copy(node.address, "device ID") end }) or ui.spacer({}),
      ui.button({ glyph = "refresh", tooltip = "refresh", onClick = function() refresh() end }),
      ui.label({ text = #networks > 0 and "on" or "off", color = #networks > 0 and "primary" or "on_surface_variant" }),
      ui.toggle({ checked = #networks > 0, onChange = "onPower" }),
    }),
    ui.scroll({ flexGrow = 1 }, { ui.column({ gap = 8 }, list) }),
    ui.input({ key = "join", placeholder = "network ID to join, then Enter", onSubmit = "onJoin" }),
    ui.label({ text = status, fontSize = 12, color = "on_surface_variant" }),
  })
end

function M.open(rerender)
  render = rerender
  status = "loading..."
  refresh()
end

return M
