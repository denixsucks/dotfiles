--!nonstrict
local zt = require("./zerotier.luau")

local function render(node, networks)
  if not node then
    barWidget.setGlyph("world-off")
    barWidget.setText("")
    barWidget.setTooltip("ZeroTier is not running")
    return
  end
  local lines = {}
  local connected = false
  for _, net in ipairs(networks) do
    local ip = zt.address(net)
    connected = connected or (net.status == "OK" and ip ~= nil)
    table.insert(lines, string.format("%s  %s%s", net.name ~= "" and net.name or net.id, zt.label(net.status), ip and ("  " .. ip) or ""))
  end
  barWidget.setGlyph(connected and "world" or "world-off")
  barWidget.setText("")
  barWidget.setTooltip(#lines > 0 and table.concat(lines, "\n") or "ZeroTier: no networks")
end

function update()
  noctalia.setUpdateInterval(5000)
  zt.fetch(render)
end

function onClick()
  noctalia.togglePanel("denix/zerotier:panel")
end

local busy = false

function onIpc(event, _payload)
  if event == "toggle" and not busy then
    busy = true
    zt.toggle(function()
      busy = false
      zt.fetch(render)
    end)
  end
end
