// Launch ranking and its local history, inspired by Impasto's LauncherSection.
// https://github.com/andreumassanet/impasto — GPL-3.0.
import QtQuick
import "EnglishText.js" as EnglishText
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
    id: root
    property string note: "Only applications opened from the launcher are remembered."
    readonly property int matchCount: orderCard.visibleRows
    property bool clearing: false
    contentHeight: col.implicitHeight + 34
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded; width: 5 }
    onVisibleChanged: { clearing = false; if (visible) contentY = 0; }
    Timer { id: disarm; interval: 2500; onTriggered: root.clearing = false }
    ColumnLayout {
        id: col
        width: root.width - 48
        x: 24; y: 16
        spacing: 10
        SettingsControls.Card_ {
            id: orderCard
            title: "Apps"
            SettingsControls.Row_ {
                label: "Learn from my usage"
                hint: "Frequently used applications appear first. Exact search matches take priority; older usage carries less weight."
                SettingsControls.Switch_ {
                    checked: Config.learnLauncher
                    onToggled: function (value) { Config.learnLauncher = value; }
                }
            }
            SettingsControls.Action_ {
                label: root.clearing ? "Confirm" : "Clear learned order"
                hint: "Reset the learned order. Keep your favourites and clipboard history."
                value: EnglishText.format("{0} applications", LauncherUsage.count)
                icon: "󰆴"
                onTriggered: {
                    if (!root.clearing) { root.clearing = true; disarm.restart(); return; }
                    LauncherUsage.clear(); root.clearing = false; disarm.stop();
                }
            }
        }
        SettingsControls.Note_ {
            text: "Favourites keep your chosen order. Turn learning off to return to alphabetical order."
        }
    }
}
