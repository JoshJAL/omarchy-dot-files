-- Scale, resolution and arrangement are set from the monitor panel in the top
-- bar, as are refresh rate and rotation, and saved for each monitor in
-- ~/.local/state/omarchy/monitors/settings. This file is for what the panel
-- doesn't cover, and it loads after Omarchy's defaults. A choice made in the
-- panel still wins for that monitor, unless the panel's choices are switched
-- off below.
--
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

-- Ignore the monitor panel's saved choices, so this file alone sets every
-- monitor, such as to keep the same setup in your dotfiles across machines.
-- The panel's changes then last only until Hyprland reloads. With the panel
-- off, match a monitor by its description rather than the port it's in:
-- hl.monitor({ output = "desc:Dell Inc. DELL U2723QE", mode = "preferred", position = "auto", scale = 1.5 })
-- omarchy_monitor_panel_settings = false

-- Scale every monitor without a choice of its own (Omarchy picks "auto").
-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.6 })

-- GTK and XWayland scale, a whole number (Omarchy sets 2 until a scale is
-- chosen in the panel, then follows the lowest monitor scale).
-- hl.env("GDK_SCALE", "1")

-- Keep a monitor off, such as the phantom output an Apple 6K XDR can show.
-- hl.monitor({ output = "DP-3", disabled = true })

-- Run a mode the panel doesn't offer: a resolution below 1080p or of another
-- shape, a fast rate at a resolution other than the current one, or a scale
-- outside its presets.
-- hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "auto", scale = 1.5 })

-- 10-bit color.
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, bitdepth = 10 })

-- Variable refresh rate (0 = off, 1 = always, 2 = fullscreen only, 3 = fullscreen games/video).
-- hl.config({ misc = { vrr = 2 } })

-- Kept from your earlier monitors.lua, which is saved as monitors.lua.bak.1796655262.
-- GDK_SCALE is set per machine below, since GTK only honors whole numbers and
-- the machines differ: the work laptop and the desktop run every display at
-- scale 1.0 (GDK_SCALE 1, not Omarchy's default of 2, which assumes a HiDPI
-- panel), while the Surface Book's 3000x2000 panel is HiDPI and keeps 2.
local machine = require("hypr.machine")

-- Both laptops' panels are eDP-1, and Omarchy's lid/wake script
-- (omarchy-hyprland-monitor-clamshell) reads this file as text, taking the
-- FIRST eDP-1 rule's scale and ignoring the branches below. With literals it
-- saw the work laptop's 1.0 and forced the Surface to 1 on every lid open,
-- unlock and screensaver wake. Every eDP-1 rule therefore names this local,
-- whose value is an expression the script cannot resolve, so it leaves the
-- compositor's (correct) scale alone.
local internal_scale = machine.is(machine.SURFACE) and 2.0 or 1.0

-- Three machines share this repo and their connector names overlap -- the laptop
-- and the desktop both have an HDMI-A-1 -- so the layouts cannot simply be
-- concatenated: the desktop would pick up the laptop's 3440x1440 HDMI rule the
-- moment anything was plugged into its HDMI port. Branch on the machine's DMI
-- id (hypr/machine.lua), not on connector presence: a second laptop has an
-- eDP-1 too, and the old test sent it to the work laptop's layout.
--
-- An unrecognised machine gets NO explicit rules, deliberately. With no
-- hl.monitor call Hyprland auto-arranges every display at its preferred mode,
-- which is a working desktop; a guessed layout is not. See NEW-MACHINE.md.
if machine.is(machine.LAPTOP) then
  hl.env("GDK_SCALE", "1")

  -- Work laptop, 2026-10-01. DVI-I-1 (DisplayLink) is rotated to portrait
  -- (transform = 3), so it occupies 1080x1920 in layout space. Origin is 0x0.
  --
  --   DVI-I-1   top-left (3440, 0)    1080x1920, right of the ultrawide
  --   ultrawide top-left (0, 480)     3440x1440; y = 1920 - 1440 puts its bottom
  --                                   edge level with the portrait panel's
  --   eDP-1     top-left (2480, 1920) 1920x1200; flush under both bottom edges and
  --                                   centred on the x = 3440 seam (3440 - 1920/2)
  --
  -- The DisplayLink connector number is not stable: evdi hands out a new one
  -- whenever the dock re-enumerates (it became DVI-I-2 on 2026-10-07 after a
  -- port swap, which silently dropped the rotation). Match the panel by EDID
  -- description instead of by connector name.
  --
  -- The ultrawide is matched by EDID too. It moved from HDMI-A-1 (wired to the
  -- RTX 4070) to the Thunderbolt port (Intel, DP-n) on 2026-10-19 so it stays on
  -- the host while the 4070 is passed through to the win11 VM (win11-gpu-vm/).
  hl.monitor({ output = "desc:LG Electronics LG IPS FULLHD 0x0003B989", mode = "1920x1080@60.0", position = "3440x0", scale = 1.0, vrr = 0, transform = 3 })
  hl.monitor({ output = "desc:LG Electronics LG ULTRAWIDE 0x0000AB64", mode = "3440x1440@59.97", position = "0x480", scale = 1.0, vrr = 0 })
  hl.monitor({ output = "eDP-1",    mode = "1920x1200@165.0", position = "2480x1920", scale = internal_scale, vrr = 0 })
elseif machine.is(machine.DESKTOP) then
  hl.env("GDK_SCALE", "1")

  -- Desktop (RTX 5080, both outputs on the NVIDIA card). LG ultrawide on top,
  -- Acer centered underneath: (3440 - 2560) / 2 = 440.
  --
  -- Two corrections to what nwg-displays generated on 2026-09-13:
  --   * DP-1 is a 240 Hz panel and had been left at 59.95, its lowest
  --     advertised mode.
  --   * the origin is normalized to 0x0. nwg-displays had started the pair at
  --     x=2560, leaving 2560px of dead coordinate space left of every window.
  hl.monitor({ output = "DP-2", mode = "3440x1440@99.98",  position = "0x0",      scale = 1.0 })
  hl.monitor({ output = "DP-1", mode = "2560x1440@240.00", position = "440x1440", scale = 1.0 })
elseif machine.is(machine.SURFACE) then
  -- Surface Book (Intel HD 520 only). One 13.5" 3000x2000 panel, ~263 DPI, so it
  -- runs HiDPI at scale 2 -- 1500x1000 logical -- and GTK gets GDK_SCALE 2.
  -- Mode string copied exactly as `hyprctl monitors all` lists it (59.98, the
  -- panel's own 59.985 rounded as the mode list rounds it).
  --
  -- Anything plugged in is placed to the right of the panel at its preferred
  -- mode and an auto-picked scale. That catch-all rule comes first; the panel's
  -- explicit rule after it wins for eDP-1. Lower the eDP-1 scale (e.g. 1.5) if
  -- 1500x1000 logical is too cramped.
  hl.env("GDK_SCALE", "2")
  hl.monitor({ output = "",      mode = "preferred",        position = "auto",  scale = "auto" })
  hl.monitor({ output = "eDP-1", mode = "3000x2000@59.98",  position = "0x0",   scale = internal_scale })
end
