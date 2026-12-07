# Gruvbox Quickshell configuration

A personal shell for NixOS, Hyprland and UWSM. Install directly in
~/.config/quickshell/ and launch with:

    quickshell --path ~/.config/quickshell/shell.qml

## This cleanup

Removed the disabled GitHub, Pokémon/evolution, weather, Arch update, night-light,
reading-mode, remote-mode and prompt-theme code. Removed obsolete compositor
rounding/motion-blur configuration, and inactive launcher actions. Right-clicking
the workspace indicator now opens the existing overview rather than a retired
side switcher. The settings window title is now `Settings`. Update any Hyprland title-based rule to match it.
The internal JSON key `showArch` is retained to preserve the Nix-logo visibility
preference; the icon itself is named `Icons.nixos`.

Preserved colors, media/Cava, battery behavior, notifications, brightness tracking,
Bluetooth, calendar, overview, shortcuts, profiles and the wallpaper picker.
The shell is English-only. The language selector and translation dictionaries are removed.

Settings: ~/.config/quickshell-settings.json
Launcher history: ~/.config/quickshell-launch-history.json

Extract the archive outside the installed shell and run:
    python3 apply-update.py

The updater backs up the installed shell, follows the existing Home Manager
directory symlink, copies this version and removes the obsolete translation files.
It preserves preferences and migrates last-played media history to last-track.json.
It does not modify Hyprland rules or the separate lockscreen.

## Wallpaper and monitors

Images: ~/.config/wallpaper/
Saved wallpaper link: ~/.local/state/quickshell/current-wallpaper
Hyprpaper configuration and Home Manager initialization remain user-managed.
Settings launches hyprmoncfg in Kitty; its existing window class `pocket-monitors`
is retained for compatibility with the user's keybinding and possible window rules.
The shell never installs or edits Hyprland window rules, GTK settings or portal setup.

## Dependencies

quickshell, Hyprland, hyprpaper, hypridle, hyprlock, cava, brightnessctl,
NetworkManager/nmcli, PipeWire/WirePlumber, jq, shell/coreutils, Kitty and hyprmoncfg.
UPower and BlueZ provide battery and Bluetooth services. UWSM manages the session.
See Settings > Shortcuts for the user's shortcut reference.

## Validation and limits

Qt bytecode compilation checks syntax, not a live compositor session. This update
has not been visually exercised on the user's machine. Test Settings, launcher,
workspace overview, notifications, media, brightness and wallpapers after replacing.
No Hyprland config or Nix configuration is included or changed by the updater.
See NOTICE.md and LICENSE for attribution.


## English-only update

Replace the shell files with this version, then remove the three obsolete files:
I18n.qml, translations-en.js and translations-pt.js. EnglishText.js only substitutes
values into labels; it does not translate text or select languages.

Keep your existing quickshell-settings.json. All remaining preference names and
defaults are unchanged. An old language field is no longer read by the shell.
The locale remains en_GB, matching the previous English mode; the system locale
and other applications are not changed.

The Settings window title is now Settings. If your Hyprland floating/size rule
matches the old title, change that match to ^Settings$ and reload Hyprland.
The shell's own focus command has been updated to the same title.
