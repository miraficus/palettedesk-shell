import qs.i18n
import qs.services
import QtQuick
import QtQuick.Layouts

// Animations page: easing character and layer / border motion.
ColumnLayout {
    id: pg
    readonly property var cfg: Settings.s
    spacing: 16
    visible: cfg.animationsEnabled

    SettingSection {
        title: I18n.t("Feel")
        SettingRow {
            label: I18n.t("Motion curve"); keywords: "easing bezier spring bounce snappy smooth linear overshoot elastic feel"
            description: I18n.t("The character of window, fade and workspace motion. Default keeps the springy pop-in.")
        }
        Segmented {
            Layout.fillWidth: true
            current: pg.cfg.animCurve
            onPicked: v => Settings.set("animCurve", v)
            options: [{ label: I18n.t("Default"), value: "default" }, { label: I18n.t("Snappy"), value: "snappy" }, { label: I18n.t("Smooth"), value: "smooth" },
                      { label: I18n.t("Overshoot"), value: "overshoot" }, { label: I18n.t("Bouncy"), value: "bouncy" }, { label: I18n.t("Linear"), value: "linear" }]
        }
        SettingRow {
            label: I18n.t("Border color fade"); keywords: "border animation speed focus change"
            description: I18n.t("How fast the border color changes when focus moves. Above 1× is slower.")
            ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: pg.cfg.animBorderSpeed; onMoved: v => Settings.set("animBorderSpeed", v) }
        }
        SettingRow {
            label: I18n.t("Wrap around workspaces"); keywords: "workspace wraparound loop first last"
            description: I18n.t("Scrolling past the last workspace jumps back to the first, with the slide animation.")
            Toggle { checked: pg.cfg.animWsWrap; onToggled: v => Settings.set("animWsWrap", v) }
        }
    }
    SettingSection {
        title: I18n.t("Bar & layer motion")
        SettingRow { label: I18n.t("Bar and overlays appear with"); keywords: "layer animation bar slide popin fade" }
        Segmented {
            Layout.fillWidth: true
            current: pg.cfg.animLayerStyle
            onPicked: v => Settings.set("animLayerStyle", v)
            options: [{ label: I18n.t("Slide"), value: "slide" }, { label: I18n.t("Pop in"), value: "popin 80%" }, { label: I18n.t("Fade"), value: "fade" }]
        }
        SettingRow {
            label: I18n.t("Layer animation length"); keywords: "bar layer speed slow fast duration"
            description: I18n.t("Speed of Hyprland-level layer animations (menus, notifications from other apps).")
            ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: pg.cfg.animLayerSpeed; onMoved: v => Settings.set("animLayerSpeed", v) }
        }
    }
}
