-- Otter shell keybinds (media + launcher), required from keybinds.lua.
local function command(value)
    return function() return zl.exec_command(value) end
end

local locked = { locked = true }
local locked_repeat = { locked = true, repeating = true }
local function with(options, description)
    local copy = { description = description }
    for key, value in pairs(options) do copy[key] = value end
    return copy
end

zl.bind(0, 0x1008ff13, command("otter-osd volume-up 5"), with(locked_repeat, "Raise Volume"))
zl.bind(0, 0x1008ff11, command("otter-osd volume-down 5"), with(locked_repeat, "Lower Volume"))
zl.bind(0, 0x1008ff12, command("otter-osd volume-mute-toggle"), with(locked, "Toggle Mute"))
zl.bind(0, 0x1008ff02, command("otter-osd brightness-up 5"), with(locked_repeat, "Brightness Up"))
zl.bind(0, 0x1008ff03, command("otter-osd brightness-down 5"), with(locked_repeat, "Brightness Down"))
zl.bind(0, 0xffe5, command("otter-osd caps-lock"), with(locked, "Caps Lock OSD"))
zl.bind(zl.MOD_LOGO, string.byte("d"), command("otter-launcher"), { description = "Application Launcher" })
zl.bind(zl.MOD_LOGO, zl.KEY_SPACE, command("otter-launcher"), { description = "Application Launcher" })
