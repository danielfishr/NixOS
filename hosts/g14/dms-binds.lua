-- Keep the existing workspace, floating and focus bindings instead of loading
-- the DMS shortcut preset. These commands target DMS 2.2.
hl.bind("SUPER + D", hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
hl.bind("SUPER + space", hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
hl.bind("SUPER + comma", hl.dsp.exec_cmd("dms ipc call settings focusOrToggle"))
hl.bind("SUPER + G", hl.dsp.exec_cmd("dms ipc call control-center toggle"))
hl.bind("SUPER + M", hl.dsp.exec_cmd("dms ipc call control-center openWith audioOutput"))
hl.bind("SUPER + B", hl.dsp.exec_cmd("dms ipc call bar toggle index 0"))
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd("dms ipc call notifications toggle"))
hl.bind("SUPER + X", hl.dsp.exec_cmd("dms ipc call notifications dismiss"))
hl.bind("SUPER + CTRL + up", hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"))
hl.bind("SUPER + ALT + L", hl.dsp.exec_cmd("dms ipc call lock lock"))
hl.bind("SUPER + Y", hl.dsp.exec_cmd("dms ipc call dash toggle wallpaper"))
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
