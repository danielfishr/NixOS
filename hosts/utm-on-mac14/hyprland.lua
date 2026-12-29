hl.on("hyprland.start", function()
  hl.exec_cmd("mako")
  hl.exec_cmd("waybar --config /etc/xdg/waybar/config.jsonc --style /etc/xdg/waybar/style.css")
end)

--   Super+D                  Open Fuzzel, the application launcher
--   Super+M                  Open the PipeWire volume mixer
-- Bar and notifications:
--   Super+B                  Show/hide Waybar (starts hidden; no reserved space)
--   Super+X                  Dismiss the latest Mako notification
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("fuzzel"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("pwvucontrol"))
-- NixOS wraps GTK applications, changing Waybar's process name.
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("pkill -USR1 -x 'waybar|[.]waybar-wrapped'"))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("makoctl dismiss"))

-- UTM display sized for the 14-inch Apple Silicon MacBook Pro panel.
hl.on("hyprland.start", function()
  hl.exec_cmd("hyprctl setcursor Bibata-Original-Amber 32")
end)

hl.env("XCURSOR_THEME", "Bibata-Original-Amber")
hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_SIZE", "32")

hl.monitor({
  output = "Virtual-1",
  mode = "3024x1964@60",
  position = "auto",
  scale = 2,
})

-- UTM exposes a ghost second output that would pin workspace 2 to an invisible
-- monitor, so disable it to keep Super+number workspace switching on Virtual-1.
hl.monitor({
  output = "Unknown-1",
  disabled = true,
})
