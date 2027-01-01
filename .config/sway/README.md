# Sway profile

This profile is a native Wayland configuration. The former i3 configuration
has been removed; the wallpaper assets remain in the repository for reuse.

## Components

- Waybar renders workspace state, a centered clock, and right-side system
  indicators. Polybar is not started by Sway.
- `wpctl` controls PipeWire audio.
- `grim`, `slurp`, `satty`, and `wl-copy` provide annotated screenshots.
- `swayidle` and `swaylock` provide idle handling and locking.
- `wlsunset` applies the former Redshift day/night temperatures using the
  configured location.
- Rofi uses its installed Wayland backend for launch and window selection.
- Fedora's `sway-systemd` drop-ins propagate the session environment and start
  the graphical session target. The installed WLR portal is selected by the
  system `sway-portals.conf` profile.

## Hardware notes

The audit detected a Logitech ERGO K860 keyboard and AMD Cezanne graphics.
HDMI-A-1 is connected and exposes 3440x1440. The profile does not force a
display mode because output modes are machine-specific. Add
`config.d/90-machine.conf` when a fixed mode is required.

No backlight device was present in `/sys/class/backlight`; brightness bindings
will therefore report no device on this hardware. No internal battery was
detected.

## Optional packages

The audited system does not have Mako, `brightnessctl`, or `cliphist`.
Install them with Fedora's package manager if required:

```sh
sudo dnf install waybar mako brightnessctl cliphist
```

Mako is configured in `~/.config/mako/config`. Clipboard history uses
`cliphist`; low-level clipboard transport is provided by `wl-copy` and
`wl-paste`.

The Print key opens a full-output screenshot in Satty. Shift+Print opens a
selected region. Satty can annotate, crop, copy, or save the result. Screenshots
are saved to `~/Pictures/Screenshots` when the save action is used. If Satty is
not installed, the capture is copied to the clipboard without annotation.
