-- lets the `hs` CLI run Lua in Hammerspoon (hs -c "..."), used for testing from the terminal
-- Note: over IPC, lazy hs.<module> access for a module that isn't loaded yet can stack overflow,
-- use require("hs.<module>") instead, e.g. hs -c 'return require("hs.spaces").focusedSpace()'
require("hs.ipc")

hs.loadSpoon("SpoonInstall")
Install=spoon.SpoonInstall

require('Config')

-- TODO: define all keybinds in a single config file
-- and use it in Keybinds.lua/WindowManagement.lua etc..

-- keyboard shortcuts
require('Keybinds')

-- Reverse mice scroll direction, skip touchpads
require('ScrollReverser')

-- Fix middle click for TrackPoint Keyboard II
require('TrackPointKeyboard')

-- Screen zones and hotkeys to move the keys
require('WindowManagement')

-- Launch and manage MS Teams windows
if (not Config.disableTeams) then
  hs.loadSpoon("ManageTeams")
  spoon.ManageTeams.init()
end

-- Automatically reload config on save
function reloadConfig(files)
  hs.reload()
end

configWatcher = hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", reloadConfig):start()
hs.alert.show("Config loaded")
