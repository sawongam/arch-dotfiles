-- Monitor configuration

hl.monitor({
    output = "eDP-1",
    mode = "preferred",
    position = "0x1080",
    scale = "1",
})

hl.monitor({
    output = "HDMI-A-1",
    mode = "preferred",
    position = "0x0",
    scale = "1",
})

-- monitor=HDMI-A-1,1920x1080@60,0x0,1

hl.workspace_rule({
    workspace = "2",
    monitor = "HDMI-A-1",
})

hl.workspace_rule({
    workspace = "1",
    monitor = "eDP-1",
})

-- hl.workspace_rule({
--     workspace = "2",
--     monitor = "HDMI-A-1",
-- })

-- workspace = 4, monitor:HDMI-A-1
-- monitor=HDMI-A-1, disable

-- Environment variables
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XCURSOR_THEME", "capitaine-cursors")
hl.env("XCURSOR_SIZE", "24")
-- GTK theme comes from gsettings (Adwaita-dark), set in config.reloaded below

-- Startup commands
-- exec = $HOME/.config/hypr/scripts/random_wallpaper.sh
-- exec-once = $HOME/.config/hypr/scripts/random_wallpaper.sh

-- XWayland configuration

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 5,
    bezier = "myBezier",
})
hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 5,
    bezier = "default",
    style = "popin 80%",
})
hl.animation({
    leaf = "border",
    enabled = true,
    speed = 10,
    bezier = "default",
})
hl.animation({
    leaf = "borderangle",
    enabled = true,
    speed = 8,
    bezier = "default",
})
hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 7,
    bezier = "default",
})
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 5,
    bezier = "default",
})
hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 5,
    bezier = "myBezier",
    style = "slidevert",
})

hl.device({
    name = "epic-mouse-v1",
    sensitivity = -0.5,
})

hl.window_rule({
    match = {
        class = "^(Lxappearance)$",
    },
    float = true,
})

hl.window_rule({
    match = {
        title = "^(rofi)(.*)$",
    },
    opacity = "0.8 0.8",
})

hl.window_rule({
    match = {
        class = "^(kitty)$",
    },
    opacity = "0.6 0.6",
})

hl.window_rule({
    match = {
        class = "^(wofi|thunar)$",
    },
    opacity = "0.8 0.8",
})

hl.window_rule({
    match = {
        class = "^(winbox.exe)$",
    },
    maximize = true,
})

hl.window_rule({
    match = {
        title = "^(nvim)$",
    },
    maximize = true,
})

hl.window_rule({
    match = {
        class = "^(org.telegram.desktop|vlc)$",
    },
    float = true,
})

hl.window_rule({
    match = {
        title = "^(ranger)$",
    },
    float = true,
})

hl.window_rule({
    match = {
        class = "^(org.telegram.desktop|vlc)$",
    },
    size = "60% 80%",
})

hl.window_rule({
    match = {
        title = "^(Open Files|ranger)$",
    },
    size = "60% 80%",
})

hl.window_rule({
    match = {
        class = "^(org.telegram.desktop|Open Files|ranger|vlc)$",
    },
    center = true,
})

hl.layer_rule({
    match = { namespace = "^(waybar|wofi|swaync-.*)$" },
    blur = true,
})

hl.layer_rule({
    match = { namespace = "^(waybar)$" },
    ignore_alpha = 0.3,
    xray = true,
})

local mainMod = "SUPER"

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("kitty -1"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd("wofi --conf=$HOME/.config/wofi/config"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("kitty -1 nvim"))
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. " + backslash", hl.dsp.exec_cmd("thunar"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunar"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/clipboard_history.sh"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("code"))
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd("rofimoji --selector wofi --clipboarder wl-copy --action copy"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("android-studio"))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("obsidian"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("$HOME/.scripts/random_wallpaper.sh"))
hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/delete_primary_wallpaper.sh"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/delete_secondary_wallpaper.sh"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("$HOME/.scripts/screenshot.sh"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("$HOME/.scripts/screenshot_selection.sh"))
hl.bind("ALT + Tab", hl.dsp.window.cycle_next({ next = true }))
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))
-- SUPER + l is lock, so swap lives on SHIFT (and covers all four directions)
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.swap({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.swap({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.swap({ direction = "d" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.swap({ direction = "r" }))
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize())
hl.bind("SUPER + L", hl.dsp.exec_cmd("swaylock"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +10%"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 10%-"))
hl.bind("SHIFT + XF86MonBrightnessUp", hl.dsp.exec_cmd("busctl --user -- call rs.wl-gammarelay / rs.wl.gammarelay UpdateTemperature n -500"))
hl.bind("SHIFT + XF86MonBrightnessDown", hl.dsp.exec_cmd("busctl --user -- call rs.wl-gammarelay / rs.wl.gammarelay UpdateTemperature n +500"))
hl.bind("XF86KbdBrightnessUp", hl.dsp.exec_cmd("brightnessctl -d rgb:kbd_backlight set +51"), { repeating = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d rgb:kbd_backlight set 51-"), { repeating = true })
hl.bind("XF86KbdLightOnOff", hl.dsp.exec_cmd("brightnessctl -d rgb:kbd_backlight set +51"), { repeating = true })
hl.bind("XF86AudioPlay",hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))

hl.bind(mainMod .. " + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. " + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. " + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind(mainMod .. " + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind(mainMod .. " + 7", hl.dsp.focus({ workspace = 7 }))
hl.bind(mainMod .. " + 8", hl.dsp.focus({ workspace = 8 }))
hl.bind(mainMod .. " + 9", hl.dsp.focus({ workspace = 9 }))
hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }))

hl.bind(mainMod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind(mainMod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(mainMod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(mainMod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind(mainMod .. " + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
hl.bind(mainMod .. " + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
hl.bind(mainMod .. " + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
hl.bind(mainMod .. " + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))
hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
    -- Input configuration
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        numlock_by_default = true,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
            disable_while_typing = false,
        },
    },
    cursor = {
        no_hardware_cursors = true,
    },
    -- Gesture settings
    gestures = {
        workspace_swipe_distance = 150,
    },
    -- General appearance
    general = {
        gaps_in = 1,
        gaps_out = 0,
        border_size = 0,
        col = {
            active_border = "rgba(a6e3a1cc)",
            inactive_border = "rgba(45475aaa)",
        },
        layout = "dwindle",
    },
    -- Decoration settings
    decoration = {
        rounding = 5,
        blur = {
            enabled = true,
            size = 10,
            passes = 4,
            new_optimizations = true,
            xray = true,
        },
    },
    -- Animation settings
    animations = {
        enabled = true,
    },
    -- Dwindle layout
    dwindle = {
        preserve_split = true,
    },
    -- Device-specific settings
    -- Window rules
    -- layerrule = blur,gtk-layer-shell
    -- layerrule = blur on, match:namespace ^(waybar)$, blur 1
    -- Keybindings
    -- Switch workspaces with mainMod + [0-9]
    -- Move active window to a workspace with mainMod + SHIFT + [0-9]
})

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("mako & waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("$HOME/.config/hypr/scripts/start_cliphist.sh")
    hl.exec_cmd("$HOME/.scripts/set_blue_light_filter.sh")
    hl.exec_cmd("$HOME/.config/hypr/scripts/xdg_portal_hyprland.sh")
end)

hl.on("config.reloaded", function()
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme \"Adwaita-dark\"")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
end)

