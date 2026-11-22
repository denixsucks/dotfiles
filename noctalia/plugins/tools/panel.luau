--!nonstrict
local displays = require("./displays.luau")
local zerotier = require("./zerotier_view.luau")

local tabs = {
  { id = "zerotier", title = "ZeroTier", glyph = "world", view = zerotier },
  { id = "displays", title = "Displays", glyph = "device-desktop", view = displays },
}
local active = tabs[1]

function onPower(value)
  zerotier.onPower(value)
end

function onJoin(value)
  zerotier.onJoin(value)
end

function render()
  local header = {}
  for _, tab in ipairs(tabs) do
    table.insert(header, ui.button({
      text = tab.title,
      glyph = tab.glyph,
      variant = tab == active and "primary" or "default",
      onClick = function()
        active = tab
        render()
      end,
    }))
  end
  table.insert(header, ui.spacer({ flexGrow = 1 }))
  table.insert(header, ui.button({ glyph = "close", onClick = function() panel.close() end }))

  panel.render(ui.column({ flexGrow = 1, gap = 14 }, {
    ui.row({ align = "center", gap = 8 }, header),
    active.view.view(),
  }))
end

function onOpen(context)
  for _, tab in ipairs(tabs) do
    if context == tab.id then
      active = tab
    end
  end
  render()
  zerotier.open(render)
  displays.open(render)
end
