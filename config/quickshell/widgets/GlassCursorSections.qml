import qs.i18n
import qs.services
import QtQuick
import QtQuick.Layouts

// Appearance page: glass texture and pointer theme.
ColumnLayout {
    id: pg
    readonly property var cfg: Settings.s
    spacing: 16

    SettingSection {
        title: I18n.t("Glass texture")
        SettingRow {
            label: I18n.t("Grain"); keywords: "glass noise film grain texture panel frosted"
            description: I18n.t("A fine noise over every popup and panel, like frosted glass.")
            ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; zeroText: "Off"; value: pg.cfg.glassGrain; onMoved: v => Settings.set("glassGrain", v) }
        }
        SettingRow {
            label: I18n.t("Inner glow"); keywords: "glass edge light inner shine accent rim"
            description: I18n.t("Soft accent light just inside the panel edge.")
            ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; zeroText: "Off"; value: pg.cfg.glassInner; onMoved: v => Settings.set("glassInner", v) }
        }
    }
    SettingSection {
        title: I18n.t("Mouse pointer")
        SettingRow {
            label: I18n.t("Pointer size"); keywords: "cursor size big small"
            description: I18n.t("Applies to Wayland and most apps right away; some apps need a restart.")
            ValueSlider { from: 16; to: 64; stepSize: 2; suffix: " px"; value: pg.cfg.lookCursorSize; onMoved: v => Settings.set("lookCursorSize", v) }
        }
        SettingRow { label: I18n.t("Pointer theme"); keywords: "cursor theme icons adwaita qogir"; description: I18n.t("Installed cursor themes. System default keeps whatever is set today.") }
        Segmented {
            Layout.fillWidth: true
            current: pg.cfg.lookCursorTheme
            onPicked: v => Settings.set("lookCursorTheme", v)
            options: [{ label: I18n.t("System"), value: "" }, { label: "Adwaita", value: "Adwaita" }, { label: "Qogir", value: "Qogir" },
                      { label: "Qogir Dark", value: "Qogir-Dark" }, { label: "Qogir Light", value: "Qogir-Light" }]
        }
    }
}
