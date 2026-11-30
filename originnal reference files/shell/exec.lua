-- Otter shell autostart (required from exec.lua).
zl.on("startup", function()
    for _, command in ipairs({
        "/usr/libexec/otter-files-session",
        "otter-wallpaper",
        "otter-osd",
        "otter-notifications",
        "otter-polkit",
        "otter-idle",
        "otter-theme-gen",
        "otter-weather --watch 900 --write-cache",
        "otter-search",
        "otter-clip daemon",
        "otter-bar",
    }) do
        assert(zl.exec_command(command .. " &"))
    end
end)
