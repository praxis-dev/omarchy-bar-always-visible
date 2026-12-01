# omarchy-bar-always-visible

Keeps Omarchy's top bar on screen when an app goes fullscreen. The app fills
everything below the bar instead of covering it.

- Works for both ways of going fullscreen: the Omarchy key (SUPER + F) and the
  app's own (F11 in a browser, the fullscreen button of a video).
- The app still behaves as in fullscreen: a browser hides its tabs and address
  bar, a video player hides its controls.
- Leaving works as before: SUPER + F again, or Escape / F11 in the app.
- The screensaver still covers the whole screen. Other apps can be given real
  fullscreen too, see Settings.
- Needs Omarchy with the Lua Hyprland config. Made and tested on Hyprland
  0.56.2.

## Install

```bash
git clone https://github.com/praxis-dev/omarchy-bar-always-visible ~/.local/share/omarchy-bar-always-visible
```

Add this line to `~/.config/hypr/bindings.lua`:

```lua
dofile(os.getenv("HOME") .. "/.local/share/omarchy-bar-always-visible/bar-always-visible.lua")
```

Then apply and check:

```bash
hyprctl reload && hyprctl configerrors
```

## Uninstall

Remove the line and run `hyprctl reload`.

## Settings

At the top of `bar-always-visible.lua`:

- `M.real_fullscreen`: apps that keep real fullscreen, over the bar, as Lua
  patterns matched against the window class. For example, add `"^steam_app_"`
  for Steam games. Find a window's class with `hyprctl clients`.
- `M.flush`: removes gaps, border and rounding around a window that fills the
  workspace, so it sits flush against the bar. This also applies to windows
  maximized by hand (Full width, SUPER + ALT + F). Set to `false` to keep them.

## How it works

Hyprland keeps two fullscreen states per window: the one it lays the window
out by, and the one it tells the app. When a window goes fullscreen, the
script changes the first to "maximized" and leaves the second at "fullscreen"
(the `fullscreen_state` dispatcher). A maximized window stops at the bar; the
app, told it is fullscreen, hides its own toolbars.

## License

MIT
