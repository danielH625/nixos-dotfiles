// SettingsSystem.qml — the system switches that until now only existed in
// the notch's control centre (Super+D).
//
// WHY REPEAT THEM HERE: the control centre is for a quick touch and off you go
// — it is designed for a gesture. Settings is for when you want to READ what
// each thing does before touching it (that is what the footer strip is for)
// and for what does not fit in four buttons: the battery state, which network
// you are on, how many notifications you have. None of these settings is saved
// in the rice's JSON: they are system state and ShellState reads them.
import Quickshell
import QtQuick
import "EnglishText.js" as EnglishText
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
    id: root

    property string note: "Power profiles are remembered for battery and mains power."
    readonly property int matchCount: cScreen.visibleRows + cPower.visibleRows + cProfiles.visibleRows
        + cNet.visibleRows + cNotif.visibleRows + cTerm.visibleRows

    contentHeight: col.implicitHeight + 34
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 5 }
    onVisibleChanged: if (visible) { contentY = 0; Energy.refresh(); }

    ColumnLayout {
        id: col
        width: root.width - 48
        x: 24
        y: 16
        spacing: 10

        // ─────────────────── screen ───────────────────
        SettingsControls.Card_ {
            id: cScreen
            title: "Display"

            SettingsControls.Row_ {
                shown: ShellState.bright >= 0
                label: "Brightness"
                hint: "The same brightness as the function keys, with the same OSD in the notch."
                SettingsControls.Slider_ {
                    value: Math.max(0, ShellState.bright); from: 0; to: 100; suffix: " %"
                    onMoved: function (v) { ShellState.setBrightness(v); }
                }
            }

            

            
        }

        Item { id: cProfiles; visible: false; property int visibleRows: 0 }

        // ─────────────────── power ───────────────────
        SettingsControls.Card_ {
            id: cPower
            title: "Power"

            // On a tower there is no /sys/class/power_supply/BAT*, so `batt`
            // is -1 and this row said "no battery" forever.
            // Reporting something that cannot exist on that machine is not
            // honesty, it is a gap with text in it: the three rows below were
            // already hidden for the same reason and this one was left alone
            // presiding over them. The ENERGY card does not end up empty
            // because Caffeine and the rest are still there.
            SettingsControls.Row_ {
                shown: ShellState.batt >= 0
                label: "Battery"
                hint: "Current charge according to the kernel, the same one the notch shows."
                SettingsControls.Val_ {
                    text: EnglishText.format("{0} % · {1}", ShellState.batt,
                                  ShellState.ac ? "plugged in" : "on battery")
                    color: ShellState.batt < 15 && !ShellState.ac ? Colors.crit : Colors.label2
                }
            }

            SettingsControls.Row_ {
                shown: ShellState.battHealth >= 0 || ShellState.battCycles >= 0
                label: "Health"
                hint: "Current maximum capacity against the factory capacity, according to UPower. The cycles come straight from the battery's own counter."
                SettingsControls.Val_ {
                    text: {
                        const healthText = ShellState.battHealth >= 0
                                    ? ShellState.battHealth.toFixed(0) + " %" : "no data";
                        return ShellState.battCycles >= 0
                             ? EnglishText.format("{0} · {1} cycles", healthText, ShellState.battCycles) : healthText;
                    }
                    color: ShellState.battHealth >= 0 && ShellState.battHealth < 60 ? Colors.crit
                        : ShellState.battHealth >= 0 && ShellState.battHealth < 80 ? Colors.warn : Colors.label2
                }
            }

            SettingsControls.Row_ {
                shown: ShellState.battFullWh > 0
                label: "Capacity"
                hint: "Energy it holds when fully charged against the original design. Shown in watt-hours; it is not the charge percentage right now."
                SettingsControls.Val_ {
                    text: ShellState.battDesignWh > 0
                        ? EnglishText.format("{0} of {1}", ShellState.fmtWh(ShellState.battFullWh),
                                  ShellState.fmtWh(ShellState.battDesignWh))
                        : ShellState.fmtWh(ShellState.battFullWh)
                }
            }

            SettingsControls.Row_ {
                shown: ShellState.batt >= 0
                label: "Time left"
                hint: "UPower's estimate from recent consumption. It can take a few minutes to settle after plugging in, unplugging or waking the machine."
                SettingsControls.Val_ {
                    text: ShellState.battEstimateText
                        + (ShellState.battRateW > 0.05 ? " · " + ShellState.battRateW.toFixed(1) + " W" : "")
                }
            }

            SettingsControls.Row_ {
                label: "Caffeine"
                hint: "Prevents turning off the screen and sleeping when idle. Allow idle sleep on battery disables it when unplugging; you can enable it again manually."
                SettingsControls.Switch_ {
                    checked: ShellState.caffeine
                    onToggled: function (v) { ShellState.caffeine = v; }
                }
            }

            // The text NO LONGER names RustDesk. It used to, and it promised
            // too much: the switch only touches hypridle, which is real and
            // useful for getting in over SSH or Tailscale, but remote desktop
            // WITH VIDEO needs two more things that are not there — RustDesk
            // itself, which is not installed, and switching the portal backend
            // to luminous, because Hyprland's does not implement
            // RemoteDesktop. That last one is deliberately left undone, and
            // the reason (with luminous any program can record your screen
            // without asking) is told in full in hypr/portals.conf.
            
        }

        // ─────────────────── network ───────────────────
        SettingsControls.Card_ {
            id: cNet
            title: "Network"

            SettingsControls.Row_ {
                shown: ShellState.hasWifi
                label: "Wi-Fi"
                hint: "Turns the wifi radio on or off (NetworkManager)."
                SettingsControls.Switch_ {
                    checked: ShellState.wifiOn
                    onToggled: function (v) { ShellState.setWifi(v); }
                }
            }

            SettingsControls.Action_ {
                label: "Available networks"
                hint: "Opens the network picker in the notch. Settings closes so it does not cover it."
                icon: Icons.wifi
                value: ShellState.wiredDev ? "wired"
                     : ShellState.wifiNet ? ShellState.wifiNet.name
                     : (ShellState.wifiOn || !ShellState.hasWifi) ? "not connected" : "off"
                onTriggered: {
                    ShellState.settingsOpen = false;
                    ShellState.togglePanel("network");
                }
            }

            SettingsControls.Action_ {
                label: "Network profiles"
                hint: "Manages WPA-Enterprise profiles without exposing passwords in commands: identity, EAP method and certificates are stored through NetworkManager."
                icon: Icons.wifiLock
                value: "EAP and certificates"
                onTriggered: ShellState.openNetworkProfiles()
            }
        }

        // ─────────────────── notifications ───────────────────
        SettingsControls.Card_ {
            id: cNotif
            title: "Notifications"

            SettingsControls.Row_ {
                label: "Do not disturb"
                hint: "Notifications still arrive and stay in the Control Centre, but the notch does not announce them."
                SettingsControls.Switch_ {
                    checked: ShellState.dnd
                    onToggled: function (v) { ShellState.dnd = v; }
                }
            }

            SettingsControls.Action_ {
                label: "Clear all"
                hint: "Discards every saved notification."
                icon: Icons.bell
                value: ShellState.notifCount === 0 ? "empty"
                     : EnglishText.format("{0} unread", ShellState.notifCount)
                onTriggered: ShellState.clearNotifs()
            }
        }

        // ─────────────────── terminal ───────────────────
        Item { id: cTerm; visible: false; property int visibleRows: 0 }

        SettingsControls.Note_ {
            Layout.topMargin: 10
            visible: ShellState.settingsQuery.length > 0
                     && !cScreen.visible && !cPower.visible && !cNet.visible
                     && !cNotif.visible && !cTerm.visible
            text: EnglishText.format("No System setting matches “{0}”.", ShellState.settingsQuery)
        }
    }
}
