-- NVIDIA configuration (auto-detected: activates only if NVIDIA driver is loaded)
local has_nvidia = false
local nv_f = io.open("/proc/driver/nvidia/version", "r")
if nv_f then
    has_nvidia = true
    nv_f:close()
end

if has_nvidia then
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("NVD_BACKEND", "direct")
    hl.config({
        cursor = {
            no_hardware_cursors = true,
        }
    })
end

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Monitor configuration (Laptop & Desktop friendly)
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
hl.monitor({
    output   = "eDP-4",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@165",
    position = "auto",
    scale    = 1,
    vrr      = 0,
})
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- Fix Fifine Headset hardware ALSA volume reset (if connected)
hl.exec_cmd("amixer -c Headset set Headphone 100% unmute 2>/dev/null || true")

-- end4-pC Quickshell Keybinds are managed in ~/.config/hypr/hyprland/keybinds.lua

-- Antigravity Unlocker environment variables
local ag_conf = io.open(os.getenv("HOME") .. "/.config/environment.d/ag-unlocker.conf", "r")
if ag_conf then
    for line in ag_conf:lines() do
        local k, v = line:match("^([%w_]+)=([%S]+)")
        if k and v then hl.env(k, v) end
    end
    ag_conf:close()
end

-- Grand Theft Auto V (Proton Wayland / XWayland) game presentation rule
hl.window_rule({
    match        = { class = "steam_proton", title = "Grand Theft Auto V" },
    opaque       = true,
    immediate    = true,
    idle_inhibit = "always",
    no_blur      = true,
    no_shadow    = true,
    fullscreen   = true,
})

-- Auto-start live wallpaper via mpvpaper on boot (if not already running)
hl.exec_cmd([[sh -c '(sleep 2; pgrep -x mpvpaper >/dev/null || exec $HOME/.local/bin/mpvpaper --fork -o "audio=no mute=yes loop hwdec=auto scale=spline36 interpolation=no panscan=1.0 video-scale-x=1.0 video-scale-y=1.0 video-align-x=0.5 video-align-y=0.5 load-scripts=no" DP-1 "$HOME/Pictures/Wallpapers/[Wallpaper Engine] The Last of Us HDR.mp4") >/dev/null 2>&1 &']])

-- Open Mission Center (Task Manager) with Ctrl+Shift+Esc
hl.bind("CTRL + SHIFT + ESCAPE", hl.dsp.exec_cmd("flatpak run io.missioncenter.MissionCenter"))

-- Kill frozen window on click with Super+Ctrl+K
hl.bind("SUPER + CTRL + K", hl.dsp.exec_cmd("hyprctl kill"))
