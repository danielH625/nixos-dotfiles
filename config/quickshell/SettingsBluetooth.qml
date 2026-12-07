// SettingsBluetooth.qml — bluetooth devices via Quickshell.Bluetooth (Bluez),
// replacing the rofi menu. Pair, connect, disconnect and forget.
//
// WHAT THIS VERSION FIXES: if the adapter is blocked by rfkill (which is how
// this laptop normally keeps it, for the battery), the screen said "Bluetooth
// off, turn it on with the switch" — and the switch did absolutely nothing,
// because with a soft-block Bluez ignores `enabled`. Now it says so plainly,
// the switch goes dead so as not to lie, and there is a button that runs
// `rfkill unblock` (the user has an ACL on /dev/rfkill, so no sudo is needed).
import Quickshell
import Quickshell.Bluetooth
import QtQuick
import "EnglishText.js" as EnglishText
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
    id: root

    property string note: "It only looks for devices while this section is open."
    readonly property int matchCount: cAdapter.visibleRows + cPaired.visibleRows + cNearby.visibleRows

    contentHeight: col.implicitHeight + 34
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 5 }
    onVisibleChanged: {
        if (visible) contentY = 0;
        // discovery is governed by a single Binding in ShellState
        ShellState.btScanWanted = visible;
    }
    Component.onDestruction: ShellState.btScanWanted = false

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool blocked: ShellState.btBlocked
    readonly property bool on_: root.adapter ? root.adapter.enabled : false

    ColumnLayout {
        id: col
        width: root.width - 48
        x: 24
        y: 16
        spacing: 10

        SettingsControls.Card_ {
            id: cAdapter
            title: "Adapter"

            SettingsControls.Row_ {
                label: "Bluetooth"
                active: !root.blocked && root.adapter !== null
                hint: root.blocked
                    ? "It cannot be switched on: the radio is blocked by rfkill (soft-block). Unblock it below."
                    : "Switches the adapter on and off."
                SettingsControls.Switch_ {
                    checked: root.on_
                    live: !root.blocked && root.adapter !== null
                    onToggled: function (v) { if (root.adapter) root.adapter.enabled = v; }
                }
            }

            SettingsControls.Action_ {
                shown: root.blocked
                label: "Unblock the radio"
                hint: "Runs “rfkill unblock bluetooth”. It is usually blocked on purpose to save battery."
                icon: "󰂲"
                value: "rfkill"
                onTriggered: Quickshell.execDetached(["rfkill", "unblock", "bluetooth"])
            }
        }

        SettingsControls.Note_ {
            Layout.topMargin: 4
            visible: !root.adapter
            text: "There is no bluetooth adapter on this machine."
        }

        // This state has to be explained without hovering: a switch that is
        // off and does not respond either looks like a broken app.
        SettingsControls.Note_ {
            Layout.topMargin: 4
            visible: root.blocked
            text: "The radio is blocked by rfkill (soft-block), so Bluez ignores the switch. It is usually left like this on purpose to save battery."
        }

        SettingsControls.Card_ {
            id: cPaired
            title: "My Devices"

            Repeater {
                // Same as in BluetoothPanel: this section also asks for discovery
                // while it is open (btScanWanted), so the list rebuilds itself,
                // and with an array every row was recreated. onItemRemoved goes
                // through Qt.callLater on purpose: Qt emits that signal BEFORE
                // unparenting the row, so recount() would still count it and the
                // card would stay visible and empty when the last device left.
                // It did not show before because the array was a reset and the
                // last signal was always onItemAdded.
                model: ScriptModel {
                    values: ShellState.btPaired
                    comparisonMode: ObjectComparison.Identity
                }
                onItemAdded: cPaired.recount()
                onItemRemoved: Qt.callLater(cPaired.recount)
                DevRow {}
            }
        }

        SettingsControls.Card_ {
            id: cNearby
            title: "Available"

            Repeater {
                model: ScriptModel {
                    values: root.on_ ? ShellState.btNearby : []
                    comparisonMode: ObjectComparison.Identity
                }
                onItemAdded: cNearby.recount()
                onItemRemoved: Qt.callLater(cNearby.recount)
                DevRow {}
            }
        }

        SettingsControls.Empty_ {
            Layout.topMargin: 4
            visible: ShellState.settingsQuery.length === 0
                && root.on_ && ShellState.btNearby.length === 0
            icon: "󰂯"
            title: "Looking for devices"
            body: "Bring the device close and put it into pairing mode. It will show up here as soon as Bluez finds it."
        }

        SettingsControls.Empty_ {
            Layout.topMargin: 4
            visible: ShellState.settingsQuery.length === 0 && !root.on_ && !root.blocked
                && root.adapter !== null && ShellState.btPaired.length === 0
            icon: "󰂲"
            title: "Bluetooth is off"
            body: "Switch it on above to find and pair nearby devices."
        }
    }

    // ─────────────── device row ────────────────
    component DevRow: Rectangle {
        id: dev
        required property var modelData

        readonly property string name_: ShellState.btLabel(dev.modelData)
        readonly property string state_: dev.modelData.pairing ? "Pairing…"
            : dev.modelData.connected
                ? (dev.modelData.batteryAvailable
                    ? EnglishText.format("Connected · {0} %", Math.round(dev.modelData.battery * 100))
                    : "Connected")
            : (dev.modelData.paired || dev.modelData.bonded) ? "Paired" : ""

        readonly property bool isSettingsRow: true
        readonly property bool matches: ShellState.settingsMatch(dev.name_, dev.modelData.address || "")
        function _recount() {
            let p = dev.parent;
            while (p) { if (p.isSettingsCard) { p.recount(); return; } p = p.parent; }
        }
        onMatchesChanged: dev._recount()
        Component.onCompleted: dev._recount()

        Layout.fillWidth: true
        Layout.preferredHeight: 44
        visible: dev.matches
        radius: Appearance.radS
        color: dev.modelData.connected ? Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.18)
             : dMa.containsMouse ? Colors.fill2 : "transparent"
        Behavior on color { ColorAnimation { duration: Appearance.mQuick; easing.type: Easing.OutQuad } }

        RowLayout {
            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
            spacing: 12

            Text {
                text: dev.modelData.connected ? "󰂱" : "󰂯"
                color: dev.modelData.connected ? Colors.accentInk : Colors.label2
                font.family: Appearance.font
                font.pixelSize: 15
            }

            Text {
                Layout.fillWidth: true
                text: dev.name_
                color: Colors.label
                elide: Text.ElideRight
                font.family: Appearance.fontUI
                font.pixelSize: Appearance.fsS
                font.weight: dev.modelData.connected ? Font.Medium : Font.Normal
            }

            Text {
                visible: dev.state_.length > 0
                text: dev.state_
                color: dev.modelData.connected ? Colors.accentInk : Colors.label3
                font.family: Appearance.fontUI
                font.pixelSize: Appearance.fsXS
                font.features: ({ "tnum": 1 })   // the battery % refreshes by itself: keep it from jittering
            }

            // forget
            Text {
                visible: dMa.containsMouse && (dev.modelData.paired || dev.modelData.bonded)
                text: "󰩹"
                color: fMa.containsMouse ? Colors.crit : Colors.label3
                font.family: Appearance.font
                font.pixelSize: Appearance.fsM
                MouseArea {
                    id: fMa
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: ShellState.settingsHint = EnglishText.format("Forget “{0}”: removes the pairing.", dev.name_)
                    onClicked: dev.modelData.forget()
                }
            }
        }

        MouseArea {
            id: dMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            z: -1
            onEntered: ShellState.settingsHint = dev.modelData.address
                ? dev.name_ + " · " + dev.modelData.address
                : dev.name_
            onExited: ShellState.settingsHint = ""
            onClicked: {
                const d = dev.modelData;
                if (d.connected) d.disconnect();
                else if (d.paired || d.bonded) d.connect();
                else ShellState.toast(Icons.bluetooth, "New pairing needs a Bluetooth agent; not enabled in this test.");
            }
        }
    }
}
