import qs.i18n
import qs.services
import QtQuick
import QtQuick.Layouts

// Settings > Behavior > Hot corners: a little monitor, click a corner to choose what it does.
SettingSection {
    id: sec
    title: I18n.t("Hot corners")
    property string editing: "tl"
    readonly property var corners: Settings.s.hotCorners ?? ({})
    readonly property var actions: [
        { label: I18n.t("Nothing"), value: "none" }, { label: I18n.t("Overview"), value: "overview" }, { label: I18n.t("Launcher"), value: "launcher" },
        { label: I18n.t("Control center"), value: "controlcenter" }, { label: I18n.t("Dashboard"), value: "dashboard" }, { label: I18n.t("Settings"), value: "settings" },
        { label: I18n.t("Cheatsheet"), value: "cheatsheet" }, { label: I18n.t("Clipboard"), value: "clipboard" }, { label: I18n.t("Wallpapers"), value: "wallpaper" },
        { label: I18n.t("Scratchpad"), value: "special" }, { label: I18n.t("Power menu"), value: "power" }, { label: I18n.t("Lock"), value: "lock" },
        { label: I18n.t("Run command"), value: "command" },
    ]
    readonly property var names: ({ tl: "top left", tr: "top right", bl: "bottom left", br: "bottom right" })
    function actionLabel(a) { return (actions.find(x => x.value === a) ?? actions[0]).label; }
    function patch(corner, key, v) {
        const all = Object.assign({}, corners);
        all[corner] = Object.assign({ action: "none", command: "" }, all[corner] ?? {});
        all[corner][key] = v;
        Settings.set("hotCorners", all);
    }

    SettingRow {
        label: I18n.t("Enable hot corners")
        description: I18n.t("Rest the pointer in a corner for a moment to trigger it")
        keywords: "screen corner edge mouse action overview"
        Toggle { checked: Settings.s.hotCornersEnabled; onToggled: v => Settings.set("hotCornersEnabled", v) }
    }
    SettingRow {
        label: I18n.t("Delay"); description: I18n.t("How long the pointer must stay in the corner")
        ValueSlider { from: 0; to: 1000; stepSize: 50; suffix: " ms"; value: Settings.s.hotCornerDelay; onMoved: v => Settings.set("hotCornerDelay", v) }
    }
    SettingRow {
        label: I18n.t("Corner size"); description: I18n.t("Bigger is easier to hit, but covers screen pixels")
        ValueSlider { from: 1; to: 40; stepSize: 1; suffix: " px"; value: Settings.s.hotCornerSize; onMoved: v => Settings.set("hotCornerSize", v) }
    }
    SettingRow {
        label: I18n.t("Work over fullscreen windows")
        description: I18n.t("Off = ignored while a window is fullscreen (so games don't trigger them)")
        Toggle { checked: Settings.s.hotCornersFullscreen; onToggled: v => Settings.set("hotCornersFullscreen", v) }
    }

    // the monitor
    Rectangle {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 420
        Layout.preferredHeight: 236
        radius: 10
        color: Theme.alpha(Theme.surface, 0.6)
        border.width: 2
        border.color: Theme.alpha(Theme.outline, 0.6)
        Text { anchors.centerIn: parent; text: I18n.t("Click a corner"); color: Theme.outline; font.family: Theme.font; font.pixelSize: Theme.fontSize - 1 }
        Repeater {
            model: ["tl", "tr", "bl", "br"]
            Rectangle {
                id: cbtn
                required property string modelData
                readonly property bool sel: sec.editing === modelData
                readonly property string act: sec.corners[modelData]?.action ?? "none"
                width: 120; height: 44; radius: 10
                x: modelData[1] === "l" ? 8 : parent.width - width - 8
                y: modelData[0] === "t" ? 8 : parent.height - height - 8
                color: sel ? Theme.primary : Theme.alpha(Theme.surfaceContainerHigh, cm.containsMouse ? 0.95 : 0.7)
                border.width: act !== "none" && !sel ? 1 : 0
                border.color: Theme.primary
                Text {
                    anchors.centerIn: parent
                    width: parent.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: sec.actionLabel(cbtn.act)
                    color: cbtn.sel ? Theme.textOnPrimary : cbtn.act === "none" ? Theme.subtext : Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                }
                MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sec.editing = cbtn.modelData }
            }
        }
    }

    Text {
        text: I18n.t("Action for the %1 corner").replace("%1", I18n.t(sec.names[sec.editing]))
        color: Theme.subtext
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 1
    }
    Segmented {
        Layout.fillWidth: true
        current: sec.corners[sec.editing]?.action ?? "none"
        onPicked: v => sec.patch(sec.editing, "action", v)
        options: sec.actions
    }
    SettingText {
        visible: (sec.corners[sec.editing]?.action ?? "none") === "command"
        Layout.fillWidth: true
        placeholder: I18n.t("shell command, e.g. kitty")
        text: sec.corners[sec.editing]?.command ?? ""
        onSubmitted: t => sec.patch(sec.editing, "command", t)
    }
}
