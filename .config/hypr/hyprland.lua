-- Hyprland 0.57+ compositor config. Hypridle and Hyprlock still use .conf files.
local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local hypr_dir = config_home .. "/hypr"

-- Keep per-machine output settings out of Git. Use a safe default on fresh setups.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
local monitors_path = hypr_dir .. "/monitors.lua"
local monitors_file = io.open(monitors_path, "r")
if monitors_file then
    monitors_file:close()
    dofile(monitors_path)
end

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XKB_DEFAULT_LAYOUT", "us,us")
hl.env("XKB_DEFAULT_VARIANT", ",colemak_dh")
hl.env("XKB_DEFAULT_OPTIONS", "grp:win_space_toggle")

hl.on("hyprland.start", function()
    hl.exec_cmd("vesktop --start-minimized --ozone-platform=wayland")
    hl.exec_cmd("~/.config/hypr/custom/workspace-wallpaper.sh")
end)

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 20,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(757f9aee)", "rgba(d7dde8ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = true, range = 4, render_power = 3, color = 0xee1a1a1a },
        blur = { enabled = true, size = 3, passes = 1, vibrancy = 0.1696 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    master = { new_status = "master" },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
    input = {
        kb_layout = "us",
        kb_variant = "colemak_dh",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = true },
    },
    gestures = { workspace_swipe_touch = false },
})

-- The external keyboards already apply their own layout in firmware.
for _, name in ipairs({
    "zmk-project-corne-keyboard",
    "zmk-project-sofle_oled-keyboard",
    "sofle_oled-keyboard",
    "sonix-usb-device",
}) do
    hl.device({ name = name, kb_layout = "us", kb_variant = "", resolve_binds_by_sym = true })
end

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })

local curves = {
    easeOutCirc = { { 0, 0.48 }, { 0.38, 1 } },
    liner = { { 1, 1 }, { 1, 1 } },
    md3_decel = { { 0.05, 0.80 }, { 0.10, 0.97 } },
    menu_accel = { { 0.20, 0 }, { 0.82, 0.10 } },
    menu_decel = { { 0.05, 0.82 }, { 0, 1 } },
    wind = { { 0.05, 0.85 }, { 0.03, 0.97 } },
    winIn = { { 0.07, 0.88 }, { 0.04, 0.99 } },
}
for name, points in pairs(curves) do
    hl.curve(name, { type = "bezier", points = points })
end

for _, animation in ipairs({
    { "border", 1.6, "liner" },
    { "borderangle", 82, "liner", "loop" },
    { "windowsIn", 3.2, "winIn", "slide" },
    { "windowsOut", 2.8, "easeOutCirc" },
    { "windowsMove", 3.0, "wind", "slide" },
    { "fade", 1.8, "md3_decel" },
    { "layersIn", 1.8, "menu_decel", "slide" },
    { "layersOut", 1.5, "menu_accel", "slide" },
    { "fadeLayersIn", 1.6, "menu_decel" },
    { "fadeLayersOut", 1.8, "menu_accel" },
    { "workspaces", 4.0, "menu_decel", "slide" },
    { "specialWorkspace", 2.3, "md3_decel", "slidefadevert 15%" },
}) do
    local leaf, speed, bezier, style = table.unpack(animation)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = bezier, style = style })
end

local bind, dsp = hl.bind, hl.dsp
local function bind_exec(keys, command, flags)
    bind(keys, dsp.exec_cmd(command), flags)
end

bind_exec("SUPER + T", "kitty")
bind_exec("SUPER + B", "zen")
bind("SUPER + Q", dsp.window.close())
bind("SUPER + M", dsp.exit())
bind_exec("SUPER + E", "thunar")
bind("SUPER + V", dsp.window.float({ action = "toggle" }))
bind_exec("SUPER + R", "rofi -show combi")
bind_exec("SUPER + SHIFT + R", "rofi -show run")
bind("SUPER + P", dsp.window.pseudo())
bind("SUPER + J", dsp.layout("togglesplit"))
bind_exec("SUPER + L", "hyprlock")
bind_exec("SUPER + D", "~/.config/hypr/custom/toggle-monitor.sh")
bind_exec("SUPER + ALT + T", "~/scripts/theme/toggle-theme.sh")
bind_exec("SUPER + ALT + N", "~/scripts/theme/toggle-night-light.sh")

for _, direction in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. direction, dsp.focus({ direction = direction }))
end

bind("ALT + R", dsp.submap("resize"))
hl.define_submap("resize", function()
    for _, resize in ipairs({
        { "L", 10, 0 }, { "right", 10, 0 },
        { "H", -10, 0 }, { "left", -10, 0 },
        { "K", 0, -10 }, { "up", 0, -10 },
        { "J", 0, 10 }, { "down", 0, 10 },
    }) do
        local key, x, y = table.unpack(resize)
        bind(key, dsp.window.resize({ x = x, y = y, relative = true }), { repeating = true })
    end
    bind("Escape", dsp.submap("reset"))
end)

for workspace = 1, 10 do
    local key = workspace % 10
    bind("SUPER + " .. key, dsp.focus({ workspace = workspace }))
    bind("SUPER + SHIFT + " .. key, dsp.window.move({ workspace = workspace }))
end
bind("SUPER + SHIFT + S", dsp.window.move({ workspace = "special:magic" }))
bind("SUPER + mouse_down", dsp.focus({ workspace = "e+1" }))
bind("SUPER + mouse_up", dsp.focus({ workspace = "e-1" }))
bind("SUPER + mouse:272", dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", dsp.window.resize(), { mouse = true })

local repeat_when_locked = { locked = true, repeating = true }
bind_exec("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", repeat_when_locked)
bind_exec("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", repeat_when_locked)
bind_exec("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", repeat_when_locked)
bind_exec("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", repeat_when_locked)
bind_exec("XF86MonBrightnessUp", "brightnessctl -e4 -n2 set 5%+", repeat_when_locked)
bind_exec("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-", repeat_when_locked)
bind_exec("XF86AudioNext", "playerctl next", { locked = true })
bind_exec("XF86AudioPause", "playerctl play-pause", { locked = true })
bind_exec("XF86AudioPlay", "playerctl play-pause", { locked = true })
bind_exec("XF86AudioPrev", "playerctl previous", { locked = true })

bind_exec("SUPER + Print", "hyprshot -m window")
bind_exec("Print", "hyprshot -m output")
bind_exec("SHIFT + Print", "hyprshot -m region")

hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})
hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

for _, rule in ipairs({
    { "kitty", 1 },
    { "firefox|zen-twilight", 2 },
    { "vesktop", 3 },
    { "steam", 4 },
    { "krita|gimp|org\\.kde\\.kdenlive", 5 },
    { "REAPER", 6 },
    { "com\\.obsproject\\.Studio", 7 },
}) do
    local classes, workspace = table.unpack(rule)
    hl.window_rule({
        name = "apps-on-workspace-" .. workspace,
        match = { class = "^(" .. classes .. ")$" },
        workspace = tostring(workspace),
    })
end

hl.window_rule({
    name = "floating-picture-in-picture",
    match = { title = "^(Picture-in-Picture|Firefox)$" },
    float = true,
    pin = true,
    size = "400 225",
})
hl.window_rule({
    name = "floating-moonboot",
    match = { class = "^moonboot$" },
    float = true,
    size = "520 440",
})
