-- Nuroneko 1.1.1 - Hyprland Lua configuration
-- Migrated from the supplied Nuroneko hyprlang dotfiles for Hyprland 0.55+.
-- The legacy *.conf files are retained as reference files, but are not loaded.

--------------------
-- ENVIRONMENT
--------------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

hl.env("GDK_BACKEND", "wayland")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("MOZ_WEBRENDER", "1")
hl.env("AMD_VULKAN_ICD", "RADV")
hl.env("RADV_PERFTEST", "aco")
hl.env("LIBVA_DRIVER_NAME", "radeonsi")
hl.env("VDPAU_DRIVER", "radeonsi")
hl.env("__GL_VRR_ALLOWED", "1")

--------------------
-- VARIABLES
--------------------
local mod = "SUPER"

-- Use absolute paths for Nuroneko user scripts. GUI sessions started by a
-- display/login manager may not inherit ~/.local/bin in PATH.
local home = os.getenv("HOME") or ""
local userBin = home .. "/.local/bin"

-- Make Nuroneko scripts available to all commands spawned by Hyprland,
-- including keybinds and bars started from a display manager. Rebuild PATH
-- from its entries so repeated config reloads do not duplicate userBin.
local pathEntries = {}
local seenPaths = {}
for entry in (os.getenv("PATH") or "/usr/local/bin:/usr/bin"):gmatch("[^:]+") do
    if entry ~= userBin and not seenPaths[entry] then
        seenPaths[entry] = true
        pathEntries[#pathEntries + 1] = entry
    end
end
hl.env("PATH", userBin .. ":" .. table.concat(pathEntries, ":"))

local function shell_quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local stateDir = (os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")) .. "/nuroneko"

local function logged_script_command(script_name, log_name)
    local script_path = shell_quote(userBin .. "/" .. script_name)
    local log_path = shell_quote(stateDir .. "/" .. log_name)
    return "mkdir -p " .. shell_quote(stateDir) .. " && " .. script_path .. " >> " .. log_path .. " 2>&1"
end

local wallpaperInitCommand = logged_script_command("wallpaper-init", "wallpaper-init.log")
local wallpaperSelectCommand = logged_script_command("wallpaper-select", "wallpaper-select.log")
local wallpaperRandomCommand = logged_script_command("wallpaper-random", "wallpaper-random.log")
local terminal = "kitty"
local terminalFm = "kitty -e yazi"
local menu = "rofi -show drun"
local rofimoji = "emoji"
local systemMonitor = "kitty -e btop"
local keybinds = "keybinds"
local toggleFloating = "toggle-floating"
local lock = "hyprlock"
local shutdown = "loginctl poweroff"
local reboot = "loginctl reboot"
local suspend = "loginctl suspend && hyprlock"
local powermenu = "wlogout"
local powerProfile = "power-profile"
local screenshot = "screenshot"
local clipboard = "cliphist.sh list"
local clipboardClear = "cliphist.sh clear"

--------------------
-- MONITORS
--------------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

--------------------
-- GENERAL APPEARANCE
--------------------
hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = { "rgb(b4befe)", "rgb(cba6f7)" }, angle = 45 },
            inactive_border = "rgba(585b7088)",
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 16,
        dim_special = 0.25,
        dim_inactive = true,
        dim_strength = 0.035,
        blur = {
            enabled = true,
            size = 4,
            passes = 1,
            noise = 0.015,
            contrast = 1.04,
            brightness = 0.96,
            xray = false,
        },
        shadow = {
            enabled = true,
            range = 12,
            render_power = 3,
            color = "rgba(00000035)",
        },
    },
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        numlock_by_default = true,
        repeat_rate = 50,
        repeat_delay = 250,
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
            scroll_factor = 0.8,
        },
    },
    dwindle = {
        preserve_split = true,
        smart_split = false,
    },
    master = {
        new_status = "master",
    },
    misc = {
        vrr = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        anr_missed_pings = 5,
        allow_session_lock_restore = true,
        animate_manual_resizes = true,
        animate_mouse_windowdragging = true,
    },
    cursor = {
        inactive_timeout = 5,
        hide_on_key_press = true,
    },
})

--------------------
-- ANIMATIONS
--------------------
hl.curve("smooth", { type = "bezier", points = { { 0.22, 1.00 }, { 0.36, 1.00 } } })
hl.curve("snappy", { type = "bezier", points = { { 0.16, 1.00 }, { 0.30, 1.00 } } })
hl.curve("gentle", { type = "bezier", points = { { 0.25, 0.80 }, { 0.25, 1.00 } } })
hl.curve("workspace", { type = "bezier", points = { { 0.18, 0.90 }, { 0.20, 1.00 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "smooth" })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "smooth", style = "slide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "smooth", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "snappy", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "smooth", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "gentle" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "workspace", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "snappy" })

--------------------
-- AUTOSTART
--------------------
hl.on("hyprland.start", function()
    -- Keep this init-system agnostic (Atelier/Runit, Artix, OpenRC, systemd).
    hl.exec_cmd("dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")

    -- Start MPD and its MPRIS bridge when atelier-config-mpd is installed.
    hl.exec_cmd("atelier-mpd-session")

    -- Start Awww, wait until its IPC socket is ready, then load the current/default wallpaper.
    hl.exec_cmd(wallpaperInitCommand)

    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    hl.exec_cmd("swaync")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
end)

--------------------
-- WINDOW RULES
--------------------
-- Ignore maximize requests from X11 clients.
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- XWayland override/floating windows.
hl.window_rule({
    name = "xwayland-empty-window-no-focus",
    match = { class = "^$", title = "^$", xwayland = true, float = true },
    no_focus = true,
})
hl.window_rule({
    name = "xwayland-floating-no-blur",
    match = { xwayland = true, float = true },
    no_blur = true,
})

-- Window opacity policy: all windows are solid by default (decoration opacity
-- remains 1.0). Only terminal emulators are allowed to be translucent.
-- Do not add a catch-all opacity rule here: that would make every application
-- (for example Dolphin and OBS Studio) semi-transparent.
local terminalClasses = "^("
    .. "kitty|Alacritty|alacritty|com.mitchellh.ghostty|ghostty|"
    .. "org.kde.konsole|konsole|foot|footclient|"
    .. "org.wezfurlong.wezterm|wezterm|"
    .. "org.gnome.Console|org.gnome.Terminal|xfce4-terminal|"
    .. "com.gexperts.Tilix|terminator|qterminal|lxterminal|"
    .. "xterm|XTerm|urxvt|URxvt|st|sakura|"
    .. "com.raggesilver.BlackBox|org.kde.yakuake"
    .. ")$"
hl.window_rule({
    name = "terminal-transparency",
    match = { class = terminalClasses },
    opacity = "0.96 override 0.96 override",
})

-- Prevent fullscreen media, music, browsers and games from triggering idle.
hl.window_rule({ match = { class = "^(.*celluloid.*|.*mpv.*|.*vlc.*|.*totem.*)$" }, idle_inhibit = "fullscreen" })
hl.window_rule({ match = { class = "^(.*[Ss]potify.*|yandex-music|.*amberol.*)$" }, idle_inhibit = "fullscreen" })
hl.window_rule({ match = { class = "^(zen|firefox|chromium|brave-browser|LibreWolf|floorp|vivaldi|opera)$" }, idle_inhibit = "fullscreen" })
hl.window_rule({ match = { class = "^(steam|steamwebhelper|gamescope|lutris|heroic|retroarch|pcsx2|RPCS3)$" }, idle_inhibit = "fullscreen" })

-- Picture-in-picture windows.
hl.window_rule({
    name = "picture-in-picture",
    match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
    float = true,
    keep_aspect_ratio = true,
    move = { "monitor_w*0.745", "monitor_h*0.74" },
    size = { "monitor_w*0.25", "monitor_h*0.25" },
    pin = true,
})

-- Floating applications.
hl.window_rule({
    name = "floating-utility-applications",
    match = {
        class = "^(blueman-manager|nm-connection-editor|qt5ct|qt6ct|nwg-look|file-roller|org.gnome.FileRoller|org.kde.ark|qalculate-qt|gnome-calculator|qalculate-gtk|speedcrunch|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol|helvum|qjackqtl|btop-popup|fastfetch-popup|yad|zenity|gpartedbin|baobab|org.gnome.Loupe|imv|feh|eog|vlc|com.meowrch.HotkeyHub|org.kde.polkit-kde-authentication-agent-1|polkit-gnome-authentication-agent-1|eartag|audiocutter|puddletag|nvidia-settings|amdgpu-top|intel-gpu-top)$",
    },
    float = true,
})

-- Dialogs and portals.
hl.window_rule({ match = { title = "^(Open|Save As|Authentication Required|Choose Files|Open File|Confirm to replace files|File Operation Progress|File Upload|Choose wallpaper|Library|Add Folder to Workspace|Select a directory|Properties)(.*)$" }, float = true })
hl.window_rule({ match = { initial_title = "^(Open File|Select Folder|Save File)$" }, float = true })
hl.window_rule({ match = { class = "^(.*dialog.*|.*[Mm]odal.*|.*[Pp]opup.*)$" }, float = true })
hl.window_rule({ match = { title = "^(.*dialog.*|.*[Mm]odal.*|.*[Pp]opup.*)$" }, float = true })
hl.window_rule({ match = { class = "^(org.freedesktop.impl.portal.desktop.hyprland|org.freedesktop.impl.portal.desktop.gtk|[Xx]dg-desktop-portal-gtk)$" }, float = true })
hl.window_rule({ match = { class = "^xdg-desktop-portal-gtk$" }, size = { "monitor_w*0.45", "monitor_h*0.55" } })

-- Scratchpad.
hl.window_rule({ name = "scratchpad-floating-off", match = { class = "^scratchpad$" }, float = false })
hl.window_rule({ name = "scratchpad-special-workspace", match = { class = "^scratchpad$" }, workspace = "special:magic" })
hl.window_rule({ match = { class = "^fastfetch-popup$" }, no_blur = true })

--------------------
-- LAYER RULES
--------------------
-- Layer rules are blur-only and do not assign window opacity; non-terminal
-- windows remain solid through the default opacity (1.0).
hl.layer_rule({
    name = "blur-ui-layers",
    match = { namespace = "^(rofi|fuzzel|notifications|swaync-notification-window|swaync-control-center|ironbar|avizo)$" },
    blur = true,
})
hl.layer_rule({ name = "no-blur-waybar", match = { namespace = "^waybar$" }, blur = false })
hl.layer_rule({
    name = "ui-layer-blur-alpha",
    match = { namespace = "^(rofi|fuzzel|notifications|swaync-notification-window|swaync-control-center|avizo)$" },
    ignore_alpha = 0,
})

--------------------
-- KEYBINDINGS
--------------------
-- Window management
hl.bind(mod .. " + Q", hl.dsp.window.close())
--hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + space", hl.dsp.window.float())
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))
---
-- Focus navigation
hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Resize and move windows
hl.bind(mod .. " + minus", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + equal", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + CTRL + minus", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
hl.bind(mod .. " + CTRL + equal", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })


hl.bind(mod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

-- Applications
hl.bind(mod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D", hl.dsp.exec_cmd(menu))

-- Utilities
hl.bind(mod .. " + E", hl.dsp.exec_cmd(rofimoji))
hl.bind(mod .. " + slash", hl.dsp.exec_cmd(keybinds))
hl.bind(mod .. " + K", hl.dsp.exec_cmd("hyprpicker -a"))

-- Clipboard, screenshots and OCR
hl.bind(mod .. " + V", hl.dsp.exec_cmd(clipboard))
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd(clipboardClear))
hl.bind("Print", hl.dsp.exec_cmd(screenshot .. " region"))
hl.bind(mod .. " + O", hl.dsp.exec_cmd("ocr-copy"))

-- Wallpapers and notifications
hl.bind(mod .. " + W", hl.dsp.exec_cmd(wallpaperSelectCommand))
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd(wallpaperRandomCommand))
hl.bind(mod .. " + N", hl.dsp.exec_cmd("swaync-client -t"))
hl.bind(mod .. " + CTRL + SHIFT + N", hl.dsp.exec_cmd("swaync-client -cp"))
hl.bind(mod .. " + CTRL + N", hl.dsp.exec_cmd("swaync-client -C"))

-- Session and power controls
hl.bind(mod .. " + Escape", hl.dsp.exec_cmd(powermenu))
hl.bind(mod .. " + CTRL + R", hl.dsp.reload_config())
hl.bind(mod .. " + SHIFT + B", hl.dsp.exec_cmd("pkill waybar || waybar"))
hl.bind(mod .. " + SHIFT + L", hl.dsp.exec_cmd(lock))
hl.bind(mod .. " + CTRL + SHIFT + L", hl.dsp.exec_cmd(lock))
hl.bind(mod .. " + CTRL + SHIFT + P", hl.dsp.exec_cmd(suspend))
hl.bind(mod .. " + CTRL + SHIFT + R", hl.dsp.exec_cmd(reboot))
hl.bind(mod .. " + CTRL + SHIFT + S", hl.dsp.exec_cmd(shutdown))
hl.bind(mod .. " + CTRL + SHIFT + Q", hl.dsp.exit())

-- Power profiles
hl.bind(mod .. " + F1", hl.dsp.exec_cmd(powerProfile .. " powersave"))
hl.bind(mod .. " + F2", hl.dsp.exec_cmd(powerProfile .. " balance"))
hl.bind(mod .. " + F3", hl.dsp.exec_cmd(powerProfile .. " performance"))

-- Workspaces
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = tostring(i) }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = tostring(i) }))
    end
    hl.bind(mod .. " + CTRL + right", hl.dsp.focus({ workspace = "r+1" }))
    hl.bind(mod .. " + CTRL + left", hl.dsp.focus({ workspace = "r-1" }))
    hl.bind(mod .. " + CTRL + down", hl.dsp.focus({ workspace = "empty" }))

    -- Mouse
    hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))


    -- Media and hardware keys
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ && swayosd-client --output-volume raise"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && swayosd-client --output-volume lower"), { locked = true, repeating = true })
    hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && swayosd-client --output-volume mute-toggle"), { locked = true })
    hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && swayosd-client --input-volume mute-toggle"), { locked = true })
    hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+ && swayosd-client --brightness raise"), { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%- && swayosd-client --brightness lower"), { locked = true, repeating = true })
    hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
    hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

    -- Hyprshade
    hl.bind(mod .. " + F9", hl.dsp.exec_cmd("hyprshade on blue-light-filter"))
    hl.bind(mod .. " + F10", hl.dsp.exec_cmd("hyprshade on vibrance"))
    hl.bind(mod .. " + SHIFT + F10", hl.dsp.exec_cmd("hyprshade off"))
