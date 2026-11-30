local function run(command)
    assert(zl.exec_command(command))
end

zl.on("startup", function()
    run("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    run("dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY")
    run("systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    run("xdg-user-dirs-update &")
    run("test -e /live/filesystem.squashfs || otter-pkg &")
    run("dconf write /org/gnome/desktop/interface/cursor-size 24 &")
    run("gsettings set org.cinnamon.desktop.default-applications.terminal exec otter-term &")
    run("test -e /live/filesystem.squashfs && otter-installer &")
    run("test -e /live/filesystem.squashfs || (otter-first-setup --if-pending && otter-welcome --at-login) &")
end)

-- The shell stack (otter, noctalia or dank) comes from pika-shell-apply.
require("shell.exec")
