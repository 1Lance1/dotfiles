hl.monitor({
    output   = "eDP-1",
    bitdepth = 10,
    icc = "/home/lance/Documents/P1 Color Profiles/TPLCD_4180_SDR.icm",
    mode     = "3840x2160@60",
    position = "auto",
    scale    = "2.0",
})

-- System Programs
local terminal    = "kitty"
local fileManager = "dolphin"

-- Startup Programs: Noctalia, Whatsapp Zapzap, Vicinae
hl.on("hyprland.start", function()
hl.exec_cmd("noctalia")
hl.exec_cmd("zapzap")
hl.exec_cmd("vicinae server")
end)

-- Vicinae Keybind
hl.bind("CTRL + Space", hl.dsp.exec_cmd("vicinae toggle"))

-- Vicinae Blur
hl.layer_rule({
    match = { namespace = "vicinae" },
    name = "vicinae-blur",
    blur = true,
    ignore_alpha = 0,
})

-- Permissions: xdg-desktop-portal, screencopy, noctalia screenshot
hl.permission({
    binary = "/nix/store/[a-z0-9]{32}-grim-[0-9.]*/bin/grim",
    type = "screencopy",
    mode = "allow",
})

hl.permission({
    binary = "/nix/store/[a-z0-9]{32}-xdg-desktop-portal-hyprland-[0-9.]*/libexec/.xdg-desktop-portal-hyprland-wrapped",
    type = "screencopy",
    mode = "allow",
})

hl.config({
    ecosystem = {
        enforce_permissions = true,
    },
})

hl.permission({
    binary = [[^/nix/store/[a-z0-9]{32}-noctalia[^/]*/bin/\.noctalia-wrapped$]],
    type = "screencopy",
    mode = "allow",
})

hl.permission("^hl-virtual-keyboard-noctalia$", "keyboard", "allow")

-- Borders and Decorations
hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 5,
        border_size = 0,
        resize_on_border = true,
        allow_tearing = false,
        layout = "scrolling",
    },

    scrolling = {
        column_width = 0.5,
        follow_focus = true,
        wrap_focus = true,
        wrap_swapcol = true,
        direction = "right",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = false,
        },

        blur = {
            enabled   = true,
            xray = true,
            size      = 3,
            passes    = 2,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    }
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy", { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Set up Workspace Rules here (future)

-- Misc
hl.config({
    misc = {
        disable_hyprland_logo = true,
    },
})

-- Input
hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity = -0.4,

        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            tap_and_drag = true,
        },
    },
})

-- Three-finger workspace gesture
hl.gesture({
    fingers = 3,
    direction = "vertical",
    action = "workspace"
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "scroll_move"
})

-- Device-specific sensitivity
hl.device({
    name = "synaptics-tm3512-010",
    sensitivity = 0.1,
    scroll_factor = 0.3
})

hl.device({
    name = "tpps/2-elan-trackpoint",
    sensitivity = -0.5,
    scroll_factor = 0.1
})


-- Keybinds
local mainMod = "SUPER"
local ipc = "noctalia msg "

-- Application Binds
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))

-- Close Window and Shutdown
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Screenshot
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("noctalia msg screenshot-region"))

-- Focus
hl.bind(mainMod .. " + Left",      hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + Right",     hl.dsp.layout("focus r"))
hl.bind(mainMod .. " + J",         hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + semicolon", hl.dsp.layout("focus r"))
hl.bind(mainMod .. " + mouse_left",      hl.dsp.layout("focus l"))
hl.bind(mainMod .. " + mouse_right",      hl.dsp.layout("focus r"))

hl.bind(mainMod .. " + Up",        hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + Down",      hl.dsp.focus({ direction = "down" }))

-- Workspace
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
    end

-- Workspace Up and Down
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + K",   hl.dsp.focus({ workspace = "e-1" }))

-- Example special workspace (scratchpad)
-- hl.bind(mainMod .. " + A",         hl.dsp.workspace.toggle_special("magic"))
-- hl.bind(mainMod .. " + SHIFT + A", hl.dsp.window.move({ workspace = "special:magic" }))

-- Move/Resize Windows
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({
    mode = "maximized"
}))

-- Resize window width
hl.bind(mainMod .. " + Minus", hl.dsp.window.resize({
    x = -75,
    y = 0,
    relative = true,
}))

hl.bind(mainMod .. " + Equal", hl.dsp.window.resize({
    x = 75,
    y = 0,
    relative = true,
}))

-- Volume
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd ("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),	   { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd ("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),           { locked = true, repeating = true })

-- Brightness
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Window Rules and Workspace Rules
local suppressMaximizeRule = hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

-- Noctalia Settings, Animations, and Blur
hl.window_rule({
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size = { 1080, 920 },
})

hl.layer_rule({
  name = "noctalia-no-anim",
  match = {
    namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
  },
  no_anim = true,
})

hl.layer_rule({
  name = "noctalia-blur",
  match = {
    namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
  },
  ignore_alpha = 0.6,
  blur = true,
  blur_popups = true,
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- For Noctalia Color templates
require("noctalia").apply_theme()
