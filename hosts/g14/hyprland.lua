hl.on("hyprland.start", function()
  hl.exec_cmd("dms run")
end)

-- Launch HyprEmoji with Windows+period.
hl.bind("SUPER + period", hl.dsp.exec_cmd("hypremoji"))
-- Open the local Cockpit administration page with Windows+semicolon.
hl.bind("SUPER + semicolon", hl.dsp.exec_cmd("xdg-open http://localhost:9090"))
hl.window_rule({
  match = { title = "^(HyprEmoji)$" },
  float = true,
  move = { "cursor_x-(window_w*0.5)", "cursor_y-(window_h*0.05)" },
})

-- Super+C (correct): copy the selected word and offer British English suggestions.
hl.bind("SUPER + C", hl.dsp.exec_cmd("spelling-suggestions"), { release = true })

hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Fallback for displays without a DMS profile.
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = 1,
})

hl.config({
  general = {
    gaps_in = 3,
    border_size = 4,
  },
})

hl.layer_rule({ match = { namespace = "^dms:.*" }, no_anim = true })

-- User-writable settings take precedence over the shared defaults.
-- Hyprland resolves the main symlink into /nix/store before searching for modules.
local configHome = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
package.path = configHome .. "/hypr/?.lua;" .. package.path
require("dms.colors")
require("dms.outputs")
require("dms.layout")
require("dms.animations")
require("dms.cursor")
require("dms.input")
require("dms.binds")
require("dms.binds-user")
require("dms.windowrules")
