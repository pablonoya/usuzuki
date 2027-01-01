# Usuzuki 薄月

[![works badge](https://cdn.jsdelivr.net/gh/nikku/works-on-my-machine@v0.2.0/badge.svg)](https://github.com/nikku/works-on-my-machine)

_Usuzuki_ (薄月) means "faint moon"
My personal Quickshell configuration for work and daily tasks 👨🏼‍💻

It's a rewrite in Quickshell of my [AwesomeWM configuration](https://github.com/pablonoya/awesomewm-configuration).

![full screenshot](./screenshots/full.webp)

### ℹ️ Details

---

- 🐧 **OS:** EndeavourOS
- 🪟 **Compositor:** Hyprland with Lua config
- 🌙 **Icons:** [Küyen](https://gitlab.com/froodo_alexis/kuyen-icons)
- 🔡 **Fonts**
  - Regular: [Manrope](https://www.gent.media/manrope)
  - Icons: [Material Symbols Rounded and Outlined](https://github.com/google/material-design-icons/tree/master/variablefont)
- ▶ Video wallpaper [here](https://www.desktophut.com/Cyberpunk-City-Pixel-HD-Live-Wallpaper-For-PC)
### ✨ Features

---

- 🎨 Personal color scheme, as the AwesomeWM version, in `theme/Theme.qml`.
- 📊 Top bar with workspaces + clients, previews, system tray, battery and privacy dots.
- 🎛 Panel with calendar, control center, media player and notification center.
- 🔒 Lockscreen with word clock and widgets.
- 🔔 Notification popups and volume/brightness OSD.
- 💻🖥 Multiple monitor support.

#### Optional features

- 🌦 Weather on the lockscreen.
- 🎶 Media controls using dominant colors from cover art.
- 📅 Google Calendar events.
- 🌙 Night light using sunsetr.
- ⚡ Asus power profiles and graphics modes.
- 🌡 NVIDIA GPU monitors.

### ⚙ Installation

---

Tested on Asus G14 (2020) with EndeavourOS and Hyprland 0.57. Window actions use Hyprland's Lua dispatchers.

Install dependencies

```sh
pikaur -S --needed \
quickshell qt6-declarative qt6-svg \
hyprland hyprshutdown \
pipewire wireplumber networkmanager network-manager-applet bluez blueman upower \
brightnessctl jq curl \
otf-manrope ttf-material-symbols-variable ttf-jetbrains-mono-nerd

# for optional features
pikaur -S --needed \
gcalendar sunsetr-bin \
asusctl supergfxctl nvidia-utils \
uv
```

Clone the project into the Quickshell config directory

```sh
git clone https://github.com/pablonoya/usuzuki $HOME/.config/quickshell
```

Replace `modules/sidepanel/control_center/pfp.jpg` with your profile picture.

Autostart it and add some keybindings in `hyprland.lua`

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("quickshell -d")
end)

hl.bind("SUPER + A", hl.dsp.exec_cmd("qs ipc call sidepanel toggle"))
hl.bind("SUPER + X", hl.dsp.exec_cmd("qs ipc call dnd toggle"))
hl.bind("SUPER + ALT + L", hl.dsp.exec_cmd("qs ipc call lock toggle"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("qs ipc call brightness increment"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("qs ipc call brightness decrement"))
```

To lock on idle and before suspend, add this to `hypridle.conf`

```ini
general {
    before_sleep_cmd = qs ipc call lock activate
}

listener {
    timeout = 300
    on-timeout = qs ipc call lock activate
}
```

<details>
<summary><b>Activate the optional features</b></summary>

#### 1. Media controls with dominant colors

Install my [dominantcolors script](https://github.com/pablonoya/dominantcolors) with uv. It must end up in `$HOME/.local/bin/dominantcolors`.

```sh
uv tool install --from git+https://github.com/pablonoya/dominantcolors.git dominantcolors
```

#### 2. Google Calendar events

Authenticate `gcalendar` once, the shell runs `gcalendar --output json` on startup.

```sh
gcalendar
```

#### 3. Weather

Create `secrets.json` in the root of this configuration with your [OpenWeather](https://openweathermap.org/) API key and location.

```json
{
  "owmAPIKey": "y0ur4p1k3yc0m35h3r3",
  "latitude": "12.345",
  "longitude": "-67.890"
}
```

#### 4. Night light

Configure [sunsetr](https://github.com/psi4j/sunsetr), then toggle it from the control center.

</details>

### 🖼 Gallery
#### Calendar
Showing gcalendar events

![calendar](./screenshots/calendar.webp)

#### Power menu
![power menu](./screenshots/power_menu.webp)

#### Client menu
![client menu](./screenshots/client_menu.webp)

#### Control center
Expanded options + audio device selection

![control center](./screenshots/control_center.webp)

#### Hardware monitors
RAM, CPU and dGPU

![hardware monitors](./screenshots/hardware_monitors.webp)

#### Lockscreen
![lockscreen](./screenshots/lockscreen.webp)

### 💡 Acknowledgments

---

- [yahr-quickshell](https://github.com/bgibson72/yahr-quickshell)
- [xenon-shell](https://github.com/MannuVilasara/xenon-shell/tree/main)
- [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell/)
- [privacy-dots](https://github.com/alvaniss/privacy-dots/)
