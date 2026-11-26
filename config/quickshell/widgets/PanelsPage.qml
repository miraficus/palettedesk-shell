import qs.i18n
import qs.services
import QtQuick
import QtQuick.Layouts

// Settings page: how popups, panels and the settings window itself look.
ColumnLayout {
    id: page
    readonly property var cfg: Settings.s
    spacing: 16

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: 4
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            Text {
                text: I18n.t("Popups & Panels")
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize + 9
                font.weight: Font.Bold
            }
            Text {
                Layout.fillWidth: true
                text: I18n.t("The look of popups, the control center, notifications, the OSD and this settings window.")
                wrapMode: Text.Wrap
                color: Theme.subtext
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 1
            }
        }
        Rectangle {
            implicitWidth: rt.implicitWidth + 28
            implicitHeight: 34
            radius: 17
            color: Theme.alpha(Theme.surfaceContainerHigh, rm.containsMouse ? 0.95 : 0.6)
            Text { id: rt; anchors.centerIn: parent; text: I18n.t("󰑓  Reset page"); color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize - 1; font.weight: Font.DemiBold }
            MouseArea { id: rm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Settings.reset(page.keys) }
        }
    }

            SettingSection {
                title: I18n.t("Panel surface")
            SettingRow {
                label: I18n.t("Accent tint"); keywords: "vibrancy color tint glass popups"
                description: I18n.t("Colours the glass with the wallpaper accent. 0 = plain surface.")
                ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: cfg.panelVibrancy; onMoved: v => Settings.set("panelVibrancy", v) }
            }
            SettingRow {
                label: I18n.t("Gloss"); keywords: "shine sheen highlight reflection"
                description: I18n.t("A soft highlight across the top of every popup")
                ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: cfg.panelGloss; onMoved: v => Settings.set("panelGloss", v) }
            }
            SettingRow {
                label: I18n.t("Corner roundness"); keywords: "corners rounded radius"
                description: I18n.t("Extra radius on top of the shell corner radius")
                ValueSlider { from: -6; to: 24; stepSize: 1; suffix: " px"; value: cfg.panelRadiusExtra; onMoved: v => Settings.set("panelRadiusExtra", v) }
            }
            SettingRow {
                label: I18n.t("Border colour"); keywords: "outline stroke"
                description: I18n.t("What the panel outline is drawn with")
                Segmented { current: cfg.panelBorderMode; onPicked: v => Settings.set("panelBorderMode", v); options: [{ label: I18n.t("Accent"), value: "accent" }, { label: I18n.t("Gradient"), value: "gradient" }, { label: I18n.t("Soft grey"), value: "soft" }, { label: I18n.t("Tertiary"), value: "tertiary" }, { label: I18n.t("None"), value: "none" }] }
            }
            SettingRow {
                label: I18n.t("Border width"); keywords: "outline stroke thickness"
                description: ""
                ValueSlider { from: 0; to: 4; stepSize: 1; suffix: " px"; value: cfg.panelBorderWidth; onMoved: v => Settings.set("panelBorderWidth", v) }
            }
            SettingRow {
                label: I18n.t("Edge accent line"); keywords: "stripe bar header"
                description: I18n.t("A coloured accent line along one edge")
                Segmented { current: cfg.panelAccentEdge; onPicked: v => Settings.set("panelAccentEdge", v); options: [{ label: I18n.t("None"), value: "none" }, { label: I18n.t("Top"), value: "top" }, { label: I18n.t("Bottom"), value: "bottom" }, { label: I18n.t("Left"), value: "left" }, { label: I18n.t("Right"), value: "right" }] }
            }
            SettingRow {
                label: I18n.t("Glow"); keywords: "neon bloom halo"
                description: I18n.t("Soft accent halo around popups")
                ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: cfg.panelGlow; onMoved: v => Settings.set("panelGlow", v) }
            }
            SettingRow {
                label: I18n.t("Shadow"); keywords: "depth elevation"
                description: I18n.t("Drop shadow under popups")
                ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: cfg.panelShadow; onMoved: v => Settings.set("panelShadow", v) }
            }
            }

            SettingSection {
                title: I18n.t("Popup entrance")
            SettingRow {
                label: I18n.t("Entrance style"); keywords: "animation open appear"
                description: I18n.t("How launcher, menus and this panel appear")
                Segmented { current: cfg.popupEntrance; onPicked: v => Settings.set("popupEntrance", v); options: [{ label: I18n.t("Zoom"), value: "zoom" }, { label: I18n.t("Bounce"), value: "bounce" }, { label: I18n.t("Slide up"), value: "slide" }, { label: I18n.t("Drop down"), value: "drop" }, { label: I18n.t("Fade"), value: "fade" }] }
            }
            SettingRow {
                label: I18n.t("Dim background"); keywords: "backdrop scrim overlay darken"
                description: I18n.t("Darken the screen behind an open popup")
                ValueSlider { from: 0; to: 0.8; stepSize: 0.05; displayScale: 100; suffix: "%"; value: cfg.popupDim; onMoved: v => Settings.set("popupDim", v) }
            }
            }

            SettingSection {
                title: I18n.t("Settings window")
            SettingRow {
                label: I18n.t("Sidebar style"); keywords: "navigation menu"
                description: I18n.t("How the selected page is marked")
                Segmented { current: cfg.uiSidebarStyle; onPicked: v => Settings.set("uiSidebarStyle", v); options: [{ label: I18n.t("Pill"), value: "pill" }, { label: I18n.t("Soft"), value: "soft" }, { label: I18n.t("Outline"), value: "outline" }, { label: I18n.t("Rail"), value: "rail" }] }
            }
            SettingRow {
                label: I18n.t("Sidebar width");
                description: ""
                ValueSlider { from: 170; to: 320; stepSize: 10; suffix: " px"; value: cfg.uiSidebarWidth; onMoved: v => Settings.set("uiSidebarWidth", v) }
            }
            SettingRow {
                label: I18n.t("Page transition"); keywords: "animation"
                description: I18n.t("How a page appears when you switch")
                Segmented { current: cfg.uiPageTransition; onPicked: v => Settings.set("uiPageTransition", v); options: [{ label: I18n.t("Slide"), value: "slide" }, { label: I18n.t("Rise"), value: "rise" }, { label: I18n.t("Side"), value: "side" }, { label: I18n.t("Fade"), value: "fade" }, { label: I18n.t("None"), value: "none" }] }
            }
            SettingRow {
                label: I18n.t("Card style"); keywords: "section group box"
                description: I18n.t("How setting groups are drawn")
                Segmented { current: cfg.uiCardStyle; onPicked: v => Settings.set("uiCardStyle", v); options: [{ label: I18n.t("Filled"), value: "filled" }, { label: I18n.t("Outlined"), value: "outlined" }, { label: I18n.t("Flat"), value: "flat" }, { label: I18n.t("Stripe"), value: "stripe" }, { label: I18n.t("Glass"), value: "glass" }] }
            }
            SettingRow {
                label: I18n.t("Card roundness");
                description: ""
                ValueSlider { from: 0; to: 28; stepSize: 1; suffix: " px"; value: cfg.uiCardRadius; onMoved: v => Settings.set("uiCardRadius", v) }
            }
            SettingRow {
                label: I18n.t("Section titles"); keywords: "heading header"
                description: ""
                Segmented { current: cfg.uiSectionTitle; onPicked: v => Settings.set("uiSectionTitle", v); options: [{ label: I18n.t("CAPS"), value: "caps" }, { label: I18n.t("Plain"), value: "plain" }, { label: I18n.t("Ruled"), value: "line" }] }
            }
            SettingRow {
                label: I18n.t("Density"); keywords: "padding spacing compact"
                description: I18n.t("Spacing inside setting groups")
                Segmented { current: cfg.uiDensity; onPicked: v => Settings.set("uiDensity", v); options: [{ label: I18n.t("Compact"), value: "compact" }, { label: I18n.t("Normal"), value: "normal" }, { label: I18n.t("Roomy"), value: "roomy" }] }
            }
            SettingRow {
                label: I18n.t("Row dividers"); keywords: "separator line"
                description: I18n.t("A hairline between settings")
                Toggle { checked: cfg.uiRowDividers; onToggled: v => Settings.set("uiRowDividers", v) }
            }
            }

            SettingSection {
                title: I18n.t("Controls")
            SettingRow {
                label: I18n.t("Switch style"); keywords: "toggle checkbox"
                description: I18n.t("Every on/off switch in the shell settings")
                Segmented { current: cfg.uiToggleStyle; onPicked: v => Settings.set("uiToggleStyle", v); options: [{ label: I18n.t("Pill"), value: "pill" }, { label: I18n.t("Square"), value: "square" }, { label: "iOS", value: "ios" }, { label: I18n.t("Dot"), value: "dot" }] }
            }
            SettingRow {
                label: I18n.t("Slider style"); keywords: "knob track"
                description: ""
                Segmented { current: cfg.uiSliderStyle; onPicked: v => Settings.set("uiSliderStyle", v); options: [{ label: I18n.t("Round"), value: "round" }, { label: I18n.t("Thin"), value: "thin" }, { label: I18n.t("Thick"), value: "thick" }, { label: I18n.t("Glow"), value: "glow" }, { label: I18n.t("Dotted"), value: "dotted" }] }
            }
            SettingRow {
                label: I18n.t("Option buttons"); keywords: "segmented tabs chips"
                description: I18n.t("The multiple-choice buttons you are looking at")
                Segmented { current: cfg.uiSegmentStyle; onPicked: v => Settings.set("uiSegmentStyle", v); options: [{ label: I18n.t("Pill"), value: "pill" }, { label: I18n.t("Square"), value: "square" }, { label: I18n.t("Soft"), value: "soft" }, { label: I18n.t("Underline"), value: "underline" }] }
            }
            }

            SettingSection {
                title: I18n.t("Control center")
            SettingRow {
                label: I18n.t("Tile height"); keywords: "density size"
                description: ""
                ValueSlider { from: 48; to: 90; stepSize: 2; suffix: " px"; value: cfg.ccTileHeight; onMoved: v => Settings.set("ccTileHeight", v) }
            }
            SettingRow {
                label: I18n.t("Tile roundness"); keywords: "corners radius"
                description: ""
                ValueSlider { from: 0; to: 32; stepSize: 1; suffix: " px"; value: cfg.ccTileRadius; onMoved: v => Settings.set("ccTileRadius", v) }
            }
            SettingRow {
                label: I18n.t("Active tile colour"); keywords: "wifi bluetooth toggle"
                description: I18n.t("How an enabled tile stands out")
                Segmented { current: cfg.ccActiveStyle; onPicked: v => Settings.set("ccActiveStyle", v); options: [{ label: I18n.t("Container"), value: "container" }, { label: I18n.t("Solid accent"), value: "accent" }, { label: I18n.t("Outline"), value: "outline" }] }
            }
            SettingRow {
                label: I18n.t("Icon shape"); keywords: "badge"
                description: ""
                Segmented { current: cfg.ccIconShape; onPicked: v => Settings.set("ccIconShape", v); options: [{ label: I18n.t("Circle"), value: "circle" }, { label: I18n.t("Rounded"), value: "rounded" }, { label: I18n.t("Square"), value: "square" }, { label: I18n.t("None"), value: "none" }] }
            }
            }

            SettingSection {
                title: I18n.t("Notification cards")
            SettingRow {
                label: I18n.t("Corner roundness"); keywords: "toast radius"
                description: ""
                ValueSlider { from: 0; to: 30; stepSize: 1; suffix: " px"; value: cfg.notifRadius; onMoved: v => Settings.set("notifRadius", v) }
            }
            SettingRow {
                label: I18n.t("Accent bar"); keywords: "stripe"
                description: ""
                Segmented { current: cfg.notifAccent; onPicked: v => Settings.set("notifAccent", v); options: [{ label: I18n.t("Left"), value: "left" }, { label: I18n.t("Top"), value: "top" }, { label: I18n.t("None"), value: "none" }] }
            }
            SettingRow {
                label: I18n.t("Time-left bar"); keywords: "progress timer countdown"
                description: I18n.t("A thin bar that shrinks until the toast disappears")
                Toggle { checked: cfg.notifProgress; onToggled: v => Settings.set("notifProgress", v) }
            }
            }

            SettingSection {
                title: I18n.t("Volume / brightness OSD")
            SettingRow {
                label: I18n.t("Corner roundness"); keywords: "radius"
                description: ""
                ValueSlider { from: 0; to: 38; stepSize: 1; suffix: " px"; value: cfg.osdRadius; onMoved: v => Settings.set("osdRadius", v) }
            }
            SettingRow {
                label: I18n.t("Width"); keywords: "size"
                description: ""
                ValueSlider { from: 220; to: 520; stepSize: 10; suffix: " px"; value: cfg.osdWidth; onMoved: v => Settings.set("osdWidth", v) }
            }
            SettingRow {
                label: I18n.t("Quarter notches"); keywords: "ticks marks"
                description: I18n.t("Tick marks on the level bar")
                Toggle { checked: cfg.osdNotches; onToggled: v => Settings.set("osdNotches", v) }
            }
            }

    readonly property var keys: ["panelVibrancy", "panelGloss", "panelRadiusExtra", "panelBorderMode", "panelBorderWidth", "panelAccentEdge", "panelGlow", "panelShadow", "popupEntrance", "popupDim", "uiSidebarStyle", "uiSidebarWidth", "uiPageTransition", "uiCardStyle", "uiCardRadius", "uiSectionTitle", "uiDensity", "uiRowDividers", "uiToggleStyle", "uiSliderStyle", "uiSegmentStyle", "ccTileHeight", "ccTileRadius", "ccActiveStyle", "ccIconShape", "notifRadius", "notifAccent", "notifProgress", "osdRadius", "osdWidth", "osdNotches"]
}
