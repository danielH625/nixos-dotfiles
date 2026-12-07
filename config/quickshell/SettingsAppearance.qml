// Customized for Daniel: Gruvbox / NixOS. Upstream attribution: NOTICE.md.
import Quickshell
import Quickshell.Hyprland
import QtQuick
import "EnglishText.js" as EnglishText
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
    id: root
    property string tab: "notch"
    readonly property bool searching: ShellState.settingsQuery.trim().length > 0

    property string actionText: "Reset"
    property bool actionDanger: true
    property bool actionConfirm: true
    property string note: "Settings are saved in ~/.config/quickshell-settings.json"
    readonly property int matchCount: cNotch.visibleRows
        + cBehav.visibleRows + cBar.visibleRows + cFont.visibleRows + cFx.visibleRows
        + cWall.visibleRows
    signal actionRun
    onActionRun: Config.reset()

    contentHeight: col.implicitHeight + 34
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 5 }
    onVisibleChanged: if (visible) contentY = 0

    ColumnLayout {
        id: col
        width: root.width - 48
        x: 24
        y: 16
        spacing: 10

        SettingsBarPreview {
            Layout.fillWidth: true
            Layout.preferredHeight: 112
            visible: !root.searching && (root.tab === "notch" || root.tab === "bar")
        }

        SettingsControls.Card_ {
            id: cNotch
            visible: visibleRows > 0 && (root.searching || root.tab === "notch")
            title: "Notch"

            SettingsControls.Row_ {
                label: "Style"
                hint: "Notch: flush with the edge, with the MacBook's inverted corners. Island: a floating pill, rounded on all four sides, like the Dynamic Island."
                RowLayout {
                    Layout.preferredWidth: 270
                    spacing: 8
                    Repeater {
                        model: ["notch", "island"]
                        SettingsPreviewTile {
                            required property string modelData
                            caption: modelData === "notch" ? "Notch" : "Island"
                            selected: Config.notchStyle === modelData
                            onPicked: Config.notchStyle = modelData
                            SettingsBarPreview {
                                anchors.fill: parent
                                attached: modelData === "notch"
                                compact: true
                            }
                        }
                    }
                }
            }

            SettingsControls.Row_ {
                label: "Colour"
                hint: "Choose black or your Gruvbox background."
                SettingsControls.Choice_ {
                    options: ["Black", "Theme"]
                    current: Config.notchColor.toString().toLowerCase() === "#000000" ? "Black" : "Theme"
                    onPicked: function (v) { Config.notchColor = (v === "Black" ? "#000000" : Colors.notchTheme); }
                }
            }

            SettingsControls.Row_ {
                label: "Band height"
                hint: "Also the height of the notch at rest, and the space reserved at the top."
                SettingsControls.Slider_ {
                    value: Config.bandH; from: 24; to: 48; suffix: " px"
                    onMoved: function (v) { Config.bandH = Math.round(v); }
                }
            }

            SettingsControls.Row_ {
                label: "Width at rest"
                hint: "For the clock on its own. If you turn on the date or the battery, the notch widens by itself."
                SettingsControls.Slider_ {
                    value: Config.idleW; from: 110; to: 380; suffix: " px"
                    onMoved: function (v) { Config.idleW = Math.round(v); }
                }
            }

            SettingsControls.Row_ {
                shown: Config.notchStyle === "island"
                label: "Gap from the edge"
                hint: "How far the island sits from the edge of the screen. It comes out of the reserved band, so it covers nothing."
                SettingsControls.Slider_ {
                    value: Config.islandGap; from: 0; to: 14; suffix: " px"
                    onMoved: function (v) { Config.islandGap = Math.round(v); }
                }
            }

            SettingsControls.Row_ {
                shown: Config.notchStyle !== "island"
                label: "Inverted corner"
                hint: "The concave sweep that joins the notch to the edge of the screen."
                SettingsControls.Slider_ {
                    value: Config.flare; from: 0; to: 22; suffix: " px"
                    onMoved: function (v) { Config.flare = Math.round(v); }
                }
            }

            SettingsControls.Row_ {
                label: Config.notchStyle === "island" ? "Rounding" : "Bottom rounding"
                hint: "How much the corners of the notch round off when it is open."
                SettingsControls.Slider_ {
                    value: Config.roundMax; from: 8; to: 40; suffix: " px"
                    onMoved: function (v) { Config.roundMax = Math.round(v); }
                }
            }
        }

        SettingsControls.Card_ {
            id: cBehav
            visible: visibleRows > 0 && (root.searching || root.tab === "notch")
            title: "Behaviour"

            SettingsControls.Row_ {
                label: "Preview on hover"
                hint: "Turn this off to open the notch with a click. Notifications and shortcuts still work."
                SettingsControls.Switch_ {
                    checked: Config.hoverPreview
                    onToggled: function (v) { Config.hoverPreview = v; }
                }
            }
            SettingsControls.Row_ {
                shown: Config.hoverPreview
                label: "Hover delay"
                hint: "How long you have to stay on it before it opens. At 0 it opens as the pointer crosses."
                SettingsControls.Slider_ {
                    value: Config.hoverDelay; from: 0; to: 900; suffix: " ms"
                    onMoved: function (v) { Config.hoverDelay = Math.round(v); }
                }
            }

            SettingsControls.Row_ {
                label: "Date at rest"
                hint: "At rest the notch shows only the time. With this it shows the date as well, and widens by itself to fit."
                SettingsControls.Switch_ {
                    checked: Config.showDate
                    onToggled: function (v) { Config.showDate = v; }
                }
            }

            SettingsControls.Row_ {
                label: "Battery in the notch"
                hint: "The battery always shows on hover; this keeps it there at rest too."
                SettingsControls.Switch_ {
                    checked: Config.showBattery
                    onToggled: function (v) { Config.showBattery = v; }
                }
            }

            SettingsControls.Row_ {
                label: "Browser media"
                hint: "Off, the notch only changes face for music players: a video in the browser no longer widens it or hides the date and the battery. It still shows up in the media panel, so you can pause it from there just the same."
                SettingsControls.Switch_ {
                    checked: Config.browserMedia
                    onToggled: function (v) { Config.browserMedia = v; }
                }
            }

            SettingsControls.Row_ {
                label: "Reserve space"
                hint: "If you turn it off, windows go right up to the edge and the notch sits over them."
                SettingsControls.Switch_ {
                    checked: Config.reserveSpace
                    onToggled: function (v) { Config.reserveSpace = v; }
                }
            }
        }

        SettingsControls.Card_ {
            id: cBar
            visible: visibleRows > 0 && (root.searching || root.tab === "bar")
            title: "Bar"

            SettingsControls.Row_ {
                label: "Background scrim"
                hint: "At 0 the bar is fully transparent. Raise it if you cannot read the glyphs over light wallpapers."
                SettingsControls.Slider_ {
                    value: Config.scrimAlpha; from: 0; to: 0.7; decimals: 2
                    onMoved: function (v) { Config.scrimAlpha = v; }
                }
            }

            SettingsControls.Row_ {
                label: "Side margin"
                hint: "How far the end islands sit from the edge of the screen."
                SettingsControls.Slider_ {
                    value: Config.sideMargin; from: 4; to: 48; suffix: " px"
                    onMoved: function (v) { Config.sideMargin = Math.round(v); }
                }
            }

            SettingsControls.Row_ {
                label: "NixOS logo"
                hint: "Show the NixOS logo on the left of the bar."
                SettingsControls.Switch_ { checked: Config.showArch; onToggled: function (v) { Config.showArch = v; } }
            }
            SettingsControls.Row_ {
                label: "Workspaces"
                hint: "The workspace dots, with the active one stretched."
                SettingsControls.Switch_ { checked: Config.showWorkspaces; onToggled: function (v) { Config.showWorkspaces = v; } }
            }
            
            SettingsControls.Row_ {
                label: "App name"
                hint: "The name of the window you have focused."
                SettingsControls.Switch_ { checked: Config.showAppName; onToggled: function (v) { Config.showAppName = v; } }
            }
            SettingsControls.Row_ {
                label: "System tray"
                hint: "The icons apps publish: nm-applet, rustdesk and so on."
                SettingsControls.Switch_ { checked: Config.showTray; onToggled: function (v) { Config.showTray = v; } }
            }
        }

        SettingsControls.Card_ {
            id: cFont
            visible: visibleRows > 0 && (root.searching || root.tab === "type")
            title: "Typeface"

            SettingsControls.Row_ {
                label: "Notch font"
                hint: "Proportional, only for the text inside the notch. The icons always use the Nerd Font."
                SettingsControls.Choice_ {
                    options: Config.fontChoices
                    current: Config.fontUI
                    onPicked: function (v) { Config.fontUI = v; }
                }
            }

            SettingsControls.Row_ {
                label: "Clock size"
                hint: "The notch clock at rest."
                SettingsControls.Slider_ {
                    value: Appearance.clockPixelSize(Config.clockSize)
                    from: Appearance.clockQuantum > 1 ? 16 : 12
                    to: 24
                    stepSize: Appearance.clockQuantum
                    suffix: " px"
                    onMoved: function (v) { Config.clockSize = Appearance.clockPixelSize(v); }
                }
            }
        }

        Item { id: cFx; visible: false; property int visibleRows: 0 }

        SettingsWallpapers {
            id: cWall
            Layout.fillWidth: true
            visible: visibleRows > 0
                && (root.searching || root.tab === "wallpapers")
}

        SettingsControls.Note_ {
            Layout.topMargin: 10
            visible: ShellState.settingsQuery.length > 0
                     && !cNotch.visible && !cBehav.visible && !cBar.visible
                     && !cFont.visible && !cFx.visible && !cWall.visible
            text: EnglishText.format("No Appearance setting matches “{0}”.", ShellState.settingsQuery)
        }
    }
}
