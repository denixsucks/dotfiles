--!nonstrict
local zt = require("./zerotier.luau")

local function render(_node, networks)
  local on = false
  for _, net in ipairs(networks) do
    on = on or net.status == "OK"
  end
  shortcut.setLabel("ZeroTier")
  shortcut.setIcon("world", "world-off")
  shortcut.setActive(on)
end

render(nil, {})

function update()
  noctalia.setUpdateInterval(5000)
  zt.fetch(render)
end

function onClick()
  noctalia.togglePanel("denix/zerotier:panel")
end
