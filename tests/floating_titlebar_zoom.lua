local module = "hypr.floating_titlebar_zoom"
package.preload[module] = assert(loadfile(arg[1]))

local workspace_tag = "omarchy-floating-workspace"
local address = "0x1234"
local original = { x = 120, y = 160, width = 800, height = 600 }
local window = {
  mapped = true, floating = true, fullscreen = 0, tags = { workspace_tag },
  at = { x = original.x, y = original.y },
  size = { x = original.width, y = original.height },
  monitor = {
    id = 0, x = 0, y = 0, width = 1920, height = 1080, scale = 1, transform = 0,
    reserved = { left = 0, top = 30, right = 0, bottom = 0 },
  },
}

local config = {
  ["general.border_size"] = 2,
  ["plugin.hyprbars.workspace_tag"] = "omarchy-titlebar",
  ["plugin.hyprbars.bar_height"] = 30,
  ["plugin.hyprbars.on_double_click"] = "stock maximize",
}
local fullscreen_action
o = { workspace_mode = function() end }
hl = {
  plugin = { hyprbars = {} },
  config = function(options)
    config["plugin.hyprbars.on_double_click"] = options.plugin.hyprbars.on_double_click
  end,
  get_config = function(key) return config[key] end,
  get_window = function(selector)
    assert(selector == "address:" .. address)
    return window
  end,
  dispatch = function(action) action() end,
  dsp = { window = {
    resize = function(spec)
      return function() window.size = { x = spec.x, y = spec.y } end
    end,
    move = function(spec)
      return function() window.at = { x = spec.x, y = spec.y } end
    end,
    tag = function(spec)
      return function()
        if spec.tag:sub(1, 1) == "+" then
          table.insert(window.tags, spec.tag:sub(2))
        else
          assert(table.remove(window.tags) == spec.tag:sub(2))
        end
      end
    end,
    fullscreen = function(spec)
      return function() fullscreen_action = spec end
    end,
  } },
}

local function double_click()
  local command = config["plugin.hyprbars.on_double_click"]
  local callback = assert(command:match("^hyprctl eval '(.*)'$"), "Omarchy's stock maximize still handles double-click")
  assert(load((callback:gsub("%%WINDOW%%", address))))()
end

require(module)
double_click()
assert(window.at.x == 2 and window.at.y == 62)
assert(window.size.x == 1916 and window.size.y == 1016)
assert(fullscreen_action == nil)
double_click()
assert(window.at.x == original.x and window.at.y == original.y)
assert(window.size.x == original.width and window.size.y == original.height)
assert(#window.tags == 1 and fullscreen_action == nil)

window.tags = { "omarchy-titlebar*" }
double_click()
assert(fullscreen_action.window == window)
assert(fullscreen_action.mode == "maximized" and fullscreen_action.action == "toggle")

-- Omarchy 4.5 can load titlebars when the first workspace switches to floating.
config["plugin.hyprbars.on_double_click"] = "stock maximize"
config["plugin.hyprbars.workspace_tag"] = ""
o.workspace_mode = function() config["plugin.hyprbars.workspace_tag"] = workspace_tag end
package.loaded[module] = nil
require(module)
assert(config["plugin.hyprbars.on_double_click"] == "stock maximize")
o.workspace_mode({ workspace = "1", mode = "floating" })
window.tags = { workspace_tag }
double_click()
assert(window.at.x == 2 and window.at.y == 62)
