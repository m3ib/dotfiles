# My Archlinux Dotfiles

## Specs

- Shell: **zsh**
- Login Manager: **greetd** (tuigreet)
- Window Manager: **hyprland**

- Bar, Notification Daemon, Wallpaper Manager: **quickshell**
- Terminal: **kitty**
- App Launcher: **rofi**
- Screen Lock: **hyprlock**
- Idle Daemon: **hypridle**
- Screenshot Utility: **hyprshot**
- Color Picker Utility: **hyprpicker**
- Wallpaper Utility: **hyprpaper**

## Installation

```bash
cd ~ # make sure you're in the home directory
git clone git@github.com:dracotato/arch-dots.git .dots
cd .dots
# with stow
stow -v . -t=~
# without stow...
# use cp to copy each directory
# and of course, install dependencies (good luck finding them ^^)
```

