--!nonstrict
local state = "OFF"
local busy = false

local labels = {
  OFF = "OFF",
  PROXY = "PROXY",
  TUN = "TUN",
  ["TUN?"] = "TUN?",
}

local function render()
  barWidget.setGlyph("shield")
  barWidget.setText(labels[state] or "OFF")

  if state == "TUN" then
    barWidget.setColor("primary")
    barWidget.setTooltip({
      { key = "Clashix", value = "service active, TUN on" },
      { key = "Mixed", value = "127.0.0.1:7890" },
      { key = "Dashboard", value = "http://127.0.0.1:8080" },
    })
  elseif state == "PROXY" then
    barWidget.setColor("tertiary")
    barWidget.setTooltip({
      { key = "Clashix", value = "service active, TUN off" },
      { key = "Mixed", value = "127.0.0.1:7890" },
      { key = "Dashboard", value = "http://127.0.0.1:8080" },
    })
  elseif state == "TUN?" then
    barWidget.setColor("error")
    barWidget.setTooltip({
      { key = "Clashix", value = "TUN interface exists but route is missing" },
      { key = "Dashboard", value = "http://127.0.0.1:8080" },
    })
  else
    barWidget.setColor("on_surface_variant")
    barWidget.setTooltip("Clashix service inactive")
  end
end

local function refresh()
  if busy then
    return
  end
  busy = true
  noctalia.runAsync("clashix-status", function(result)
    busy = false
    if result == nil or result.exitCode ~= 0 then
      state = "OFF"
    else
      local text = result.stdout:match('"text":"([^"]*)"')
      if text == "TUN" or text == "PROXY" or text == "TUN?" then
        state = text
      else
        state = "OFF"
      end
    end
    render()
  end)
end

function update()
  noctalia.setUpdateInterval(2000)
  refresh()
end

function onClick()
  noctalia.runAsync("clashix-toggle", function(_)
    refresh()
  end)
end

function onRightClick()
  noctalia.runAsync("clashix-dashboard")
end

function onMiddleClick()
  noctalia.runAsync("systemctl restart clashix.service", function(_)
    refresh()
  end)
end
