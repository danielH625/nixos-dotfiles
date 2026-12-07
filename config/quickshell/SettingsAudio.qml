// SettingsAudio.qml — audio output and input (native Pipewire, no pavucontrol).
//
// THE BUG THIS VERSION FIXES: the four output devices on this laptop are
// literally called:
//
//   "500 Series Chipset Family On-Package High Definition Audio (HD Audio) Speaker"
//   "500 Series Chipset Family On-Package High Definition Audio (HD Audio) HDMI / DisplayPort 1 Output"
//   …
//
// What tells them apart comes AT THE END, so the list showed four identical
// rows cut off at the same point and it was impossible to choose. Now:
//   1) if the node carries `nickname` (node.nick: "Speaker", "HDMI 1"), use it;
//   2) if not, strip the prefix common to all devices, worked out live — so
//      it works with any card, not just this one;
//   3) and normalize common device labels for display.
// The full name is not lost: it appears in the footer strip when you hover
// over the row.
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import "EnglishText.js" as EnglishText
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
    id: root

    property string note: "The marked device is the default one; click another to change it."
    readonly property int matchCount: cVol.visibleRows + cSinks.visibleRows + cSources.visibleRows

    contentHeight: col.implicitHeight + 34
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 5 }
    onVisibleChanged: if (visible) contentY = 0

    function nodesOf(sink) {
        const vs = Pipewire.nodes ? Pipewire.nodes.values : [];
        const out = [];
        for (let i = 0; i < vs.length; i++) {
            const n = vs[i];
            if (n.isStream) continue;          // streams are apps, not devices
            if (!n.audio) continue;
            // "Monitor of …" nodes are the output fed back in, not a microphone
            if (!n.isSink && String(n.name || "").indexOf(".monitor") >= 0) continue;
            if (n.isSink === sink) out.push(n);
        }
        return out;
    }

    readonly property var sinks: nodesOf(true)
    readonly property var sources: nodesOf(false)

    // Without this the node properties (description, volume) are not populated.
    PwObjectTracker { objects: root.sinks.concat(root.sources) }

    // Prefix common to ALL devices: it is the card's name, and it is exactly
    // what is surplus. With a single device nothing is stripped.
    readonly property string commonPrefix: {
        const all = root.sinks.concat(root.sources).map(function (n) { return String(n.description || ""); });
        if (all.length < 2) return "";
        let p = all[0];
        for (let i = 1; i < all.length; i++) {
            let j = 0;
            while (j < p.length && j < all[i].length && p[j] === all[i][j]) j++;
            p = p.slice(0, j);
            if (p.length === 0) break;
        }
        return p;
    }

    function fullName(n) {
        return String(n.description || n.nickname || n.name || "");
    }

    function shortName(n) {
        const nick = String(n.nickname || "").trim();
        let s = "";
        if (nick.length > 0 && nick.length <= 28) {
            s = nick;
        } else {
            const full = root.fullName(n);
            s = (root.commonPrefix.length > 0 && full.indexOf(root.commonPrefix) === 0)
                ? full.slice(root.commonPrefix.length) : full;
            s = s.replace(/^[\s\-–·:,()]+/, "");
        }
        return root.normalizeDeviceLabel(s.length > 0 ? s : root.fullName(n));
    }

    // ALSA names come in English and are always the same four. The device name
    // is preserved; only generic device terms are normalized for display.
    function normalizeDeviceLabel(s) {
        return s
            .replace(/HDMI \/ DisplayPort (\d+) Output/i, "HDMI $1")
            .replace(/\bDigital Microphone\b/i, "Digital microphone")
            .replace(/\bStereo Microphone\b/i, "Stereo microphone")
            .replace(/\bInternal Microphone\b/i, "Internal microphone")
            .replace(/\bMicrophone\b/i, "Microphone")
            .replace(/\bSpeakers?\b/i, "Speakers")
            .replace(/\bHeadphones\b/i, "Headphones")
            .replace(/\bHeadset\b/i, "Headphones")
            .replace(/\bBuilt-?in\b/i, "Built-in")
            .replace(/\s+(Output|Input)\b/i, "")
            .trim();
    }

    ColumnLayout {
        id: col
        width: root.width - 48
        x: 24
        y: 16
        spacing: 10

        // ─────────────────── volume ───────────────────
        SettingsControls.Card_ {
            id: cVol
            title: "Output"

            SettingsControls.Row_ {
                label: "Volume"
                hint: "The default device's. It is the same one the volume keys move."
                SettingsControls.Slider_ {
                    value: ShellState.muted ? 0 : ShellState.vol
                    from: 0; to: 100; suffix: " %"
                    onMoved: function (v) { ShellState.setVolume(v); }
                }
            }
            SettingsControls.Row_ {
                label: "Mute"
                hint: "Mutes the output without losing the level you had it at."
                SettingsControls.Switch_ {
                    checked: ShellState.muted
                    onToggled: ShellState.toggleMute()
                }
            }
        }

        // ─────────────────── output devices ───────────────────
        SettingsControls.Card_ {
            id: cSinks
            title: "Output Device"

            Repeater {
                model: root.sinks
                onItemAdded: cSinks.recount()
                onItemRemoved: cSinks.recount()
                DeviceRow { isSink: true }
            }
        }

        // ─────────────────── input devices ───────────────────
        SettingsControls.Card_ {
            id: cSources
            title: "Input Device"

            Repeater {
                model: root.sources
                onItemAdded: cSources.recount()
                onItemRemoved: cSources.recount()
                DeviceRow { isSink: false }
            }
        }

        SettingsControls.Empty_ {
            Layout.topMargin: 10
            visible: ShellState.settingsQuery.length === 0
                && root.sinks.length === 0 && root.sources.length === 0
            icon: "󰕾"
            title: "No audio devices found"
            body: "Check that PipeWire is running, or plug the device back in."
        }

        SettingsControls.Note_ {
            Layout.topMargin: 10
            visible: ShellState.settingsQuery.length > 0
                     && !cVol.visible && !cSinks.visible && !cSources.visible
            text: EnglishText.format("Nothing in Sound matches “{0}”.", ShellState.settingsQuery)
        }
    }

    // ─────────── device row ───────────
    component DeviceRow: Rectangle {
        id: dev
        required property var modelData
        property bool isSink: true

        readonly property string short_: root.shortName(dev.modelData)
        readonly property string full_: root.fullName(dev.modelData)
        readonly property bool isDefault: dev.isSink
            ? (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.id === dev.modelData.id)
            : (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.id === dev.modelData.id)

        // contract with Card_ and with the search box
        readonly property bool isSettingsRow: true
        readonly property bool matches: ShellState.settingsMatch(dev.short_, dev.full_)
        function _recount() {
            let p = dev.parent;
            while (p) { if (p.isSettingsCard) { p.recount(); return; } p = p.parent; }
        }
        onMatchesChanged: dev._recount()
        Component.onCompleted: dev._recount()

        Layout.fillWidth: true
        Layout.preferredHeight: 42
        visible: dev.matches
        radius: Appearance.radS
        color: dev.isDefault ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.18)
             : devMa.containsMouse ? Colors.fill2 : "transparent"
        Behavior on color { ColorAnimation { duration: Appearance.mQuick; easing.type: Easing.OutQuad } }

        RowLayout {
            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
            spacing: 12

            Text {
                text: dev.isSink ? "󰓃" : "󰍬"
                color: dev.isDefault ? Colors.accentInk : Colors.label2
                font.family: Appearance.font
                font.pixelSize: 15
            }
            Text {
                Layout.fillWidth: true
                text: dev.short_
                color: Colors.label
                elide: Text.ElideRight
                font.family: Appearance.fontUI
                font.pixelSize: Appearance.fsS
                font.weight: dev.isDefault ? Font.Medium : Font.Normal
            }
            Text {
                visible: dev.isDefault
                text: "default"
                color: Colors.accentInk
                font.family: Appearance.fontUI
                font.pixelSize: Appearance.fsXS
            }
            Text {
                visible: dev.isDefault
                text: "󰄬"
                color: Colors.accentInk
                font.family: Appearance.font
                font.pixelSize: Appearance.fsM
            }
        }

        MouseArea {
            id: devMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            // the long name is not lost: it lives in the window footer
            onEntered: ShellState.settingsHint = dev.full_
            onExited: if (ShellState.settingsHint === dev.full_) ShellState.settingsHint = ""
            onClicked: {
                if (dev.isSink) Pipewire.preferredDefaultAudioSink = dev.modelData;
                else Pipewire.preferredDefaultAudioSource = dev.modelData;
            }
        }
    }
}
