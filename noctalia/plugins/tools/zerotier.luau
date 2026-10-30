local M = {}

local labels = {
  OK = "connected",
  ACCESS_DENIED = "waiting for approval",
  REQUESTING_CONFIGURATION = "connecting",
  NOT_FOUND = "network not found",
  PORT_ERROR = "network error",
  CLIENT_TOO_OLD = "update ZeroTier",
}

function M.label(status)
  return labels[status] or string.lower(status or "unknown")
end

function M.address(net)
  for _, cidr in ipairs(net.assignedAddresses or {}) do
    if not string.find(cidr, ":") then
      return (string.gsub(cidr, "/%d+$", ""))
    end
  end
  return nil
end

function M.fetch(callback)
  noctalia.runAsync({ "zerotier-cli", "-j", "info" }, function(info)
    noctalia.runAsync({ "zerotier-cli", "-j", "listnetworks" }, function(list)
      local node = noctalia.json.decode(info.stdout or "")
      local networks = noctalia.json.decode(list.stdout or "")
      callback(type(node) == "table" and node or nil, type(networks) == "table" and networks or {})
    end)
  end)
end

local function savedPath()
  return noctalia.pluginDataDir() .. "/networks"
end

function M.saved()
  local ids = {}
  for id in string.gmatch(noctalia.readFile(savedPath()) or "", "%x+") do
    table.insert(ids, id)
  end
  return ids
end

local function each(ids, verb, done)
  local i = 0
  local function nextOne()
    i += 1
    if i > #ids then
      done()
      return
    end
    noctalia.runAsync({ "zerotier-cli", verb, ids[i] }, nextOne)
  end
  nextOne()
end

function M.turnOff(networks, done)
  local ids = {}
  for _, net in ipairs(networks) do
    table.insert(ids, net.id)
  end
  if #ids == 0 then
    done()
    return
  end
  noctalia.writeFile(savedPath(), table.concat(ids, "\n"))
  each(ids, "leave", done)
end

function M.turnOn(done)
  each(M.saved(), "join", done)
end

function M.toggle(done)
  M.fetch(function(_, networks)
    if #networks > 0 then
      M.turnOff(networks, done)
    else
      M.turnOn(done)
    end
  end)
end

return M
