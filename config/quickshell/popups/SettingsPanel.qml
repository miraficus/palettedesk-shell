import qs.i18n
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.services
import qs.widgets
import QtQuick
import QtQuick.Layouts

// Settings panel.  SUPER+,  /  gear in the control center  /  qs ipc call settings toggle
// Everything saves automatically to ~/.config/rice/settings.json.
Scope {
    id: root
    property int page: 0
    readonly property var cfg: Settings.s

    readonly property var pages: [
        { icon: "󰏘", name: I18n.t("Themes"),              component: themesPage },
        { icon: "󰉼", name: I18n.t("Appearance"),          component: appearancePage },
        { icon: "󰸉", name: I18n.t("Wallpaper & Colors"),  component: wallpaperPage },
        { icon: "󰂵", name: I18n.t("Blur"),                component: blurPage },
        { icon: "󰔎", name: I18n.t("Color & Display"),     component: colorPage },
        { icon: "󰖲", name: I18n.t("Windows"),             component: windowsPage },
        { icon: "󰕴", name: I18n.t("Layouts"),             component: layoutsPage },
        { icon: "󰕨", name: I18n.t("Animations"),          component: animationsPage },
        { icon: "󰍹", name: I18n.t("Displays"),            component: displaysPage },
        { icon: "󰖲", name: I18n.t("Window rules"),        component: rulesPage },
        { icon: "󰍜", name: I18n.t("Bar"),                 component: barPage },
        { icon: "󰀻", name: I18n.t("Launcher"),            component: launcherPage },
        { icon: "󰌌", name: I18n.t("Input"),               component: inputPage },
        { icon: "󰘳", name: I18n.t("Keybinds"),            component: keybindsPage },
        { icon: "󰆽", name: I18n.t("Cursor & Gestures"),   component: cursorPage },
        { icon: "󰒓", name: I18n.t("Behavior"),            component: behaviorPage },
        { icon: "󰒲", name: I18n.t("Idle & Lock"),         component: idlePage },
        { icon: "󱐋", name: I18n.t("Automation"),          component: automationPage },
        { icon: "󰖲", name: I18n.t("Desktop widgets"),     component: deskPage },
        { icon: "󰂚", name: I18n.t("Notifications & OSD"), component: notifPage },
        { icon: "󰑊", name: I18n.t("Screen Recording"),    component: recordingPage },
        { icon: "󰏆", name: I18n.t("Popups & Panels"),     component: panelsPage },
    ]

    IpcHandler {
        target: "settings"
        function toggle(): void { Globals.settingsOpen = !Globals.settingsOpen }
        // e.g.  qs ipc call settings set blurSize 12   /   ... set showStats false
        function set(key: string, value: string): string {
            if (!(key in Settings.defaults)) return "unknown setting: " + key;
            let v;
            try { v = JSON.parse(value); } catch (e) { v = value; }
            Settings.set(key, v);
            return "ok";
        }
        function get(key: string): string { return JSON.stringify(Settings.s[key]); }
        function page(index: int): void { root.page = index; Globals.settingsOpen = true; }
        function scroll(y: int): void { flick.contentY = y; }
        // e.g.  qs ipc call settings search "blur"
        function search(text: string): void { Globals.settingsOpen = true; root.query = text; }
        // jump straight to the best match, e.g.  qs ipc call settings jump "blur radius"
        function jump(text: string): string {
            Globals.settingsOpen = true;
            root.query = text;
            const r = root.results[0];
            if (!r) { return "no match"; }
            root.openResult(r);
            return root.pages[r.page].name + " > " + (r.section ? r.section + " > " : "") + r.label;
        }
    }

    // ---------- shared pieces ----------
    component PageHeader: RowLayout {
        id: ph
        property string title
        property string subtitle
        property var keys: []
        Layout.fillWidth: true
        Layout.bottomMargin: 4
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            Text {
                text: ph.title
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize + 9
                font.weight: Font.Bold
            }
            Text {
                Layout.fillWidth: true
                text: ph.subtitle
                wrapMode: Text.Wrap
                color: Theme.subtext
                font.family: Theme.font
                font.pixelSize: Theme.fontSize - 1
            }
        }
        ActionButton {
            visible: ph.keys.length > 0
            text: I18n.t("󰑓  Reset page")
            onClicked: Settings.reset(ph.keys)
        }
    }

    component ActionButton: Rectangle {
        id: ab
        property string text
        property bool primary: false
        signal clicked()
        implicitWidth: abText.implicitWidth + 28
        implicitHeight: 34
        radius: 17
        color: primary ? (abMouse.containsMouse ? Qt.lighter(Theme.primary, 1.1) : Theme.primary)
                       : Theme.alpha(Theme.surfaceContainerHigh, abMouse.containsMouse ? 0.95 : 0.6)
        scale: abMouse.pressed ? 0.95 : 1
        Behavior on scale { NumberAnimation { duration: 120 } }
        Behavior on color { ColorAnimation { duration: 150 } }
        Text {
            id: abText
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 14 }
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: ab.text
            color: ab.primary ? Theme.textOnPrimary : Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize - 1
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: abMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: ab.clicked()
        }
    }

    component MiniButton: Rectangle {
        id: mb
        property string icon
        property bool enabledState: true
        signal clicked()
        implicitWidth: 30
        implicitHeight: 30
        radius: 15
        opacity: enabledState ? 1 : 0.35
        color: Theme.alpha(Theme.surfaceContainerHigh, mbMouse.containsMouse && enabledState ? 0.95 : 0.6)
        Text {
            anchors.centerIn: parent
            text: mb.icon
            color: Theme.primary
            font.family: Theme.font
            font.pixelSize: 14
        }
        MouseArea {
            id: mbMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: mb.enabledState
            cursorShape: Qt.PointingHandCursor
            onClicked: mb.clicked()
        }
    }

    // ---------- pages ----------
    Component {
        id: themesPage
        ColumnLayout {
            id: themes
            spacing: 16
            property string saveMsg: ""
            property string exportName: ""
            property bool bundleWall: false
            property string rights: ""
            property string shareMsg: ""
            property string rollStyle: ""
            property string rollColor: ""
            PageHeader {
                title: I18n.t("Themes")
                subtitle: I18n.t("One click changes the wallpaper, colors, bar, window style and layout together. Tweak anything on the other pages afterwards; input, keybinds and display scale are never touched.")
            }
            SettingSection {
                title: I18n.t("Random theme")
                SettingRow {
                    label: I18n.t("Surprise me"); keywords: "random theme randomize shuffle roll dice generate surprise"
                    description: Presets.rolling ? I18n.t("Rolling…")
                               : Presets.lastRoll !== "" ? I18n.t("Rolled: ") + Presets.lastRoll + I18n.t(". Like it? Save it below. Not keen? Roll again, or use “Previous look” to go back.")
                               : I18n.t("Builds a whole new look that is designed to work: a style, matching colours, and a wallpaper that suits it. Never touches input, keybinds or display scale.")
                }
                ActionButton {
                    Layout.maximumWidth: parent.width
                    primary: true
                    text: Presets.rolling ? I18n.t("󰑓  Rolling…") : I18n.t("󰐱  Roll a random theme")
                    onClicked: if (!Presets.rolling) Presets.random(themes.rollStyle, themes.rollColor)
                }
                SettingRow {
                    label: I18n.t("Style"); keywords: "random theme style glass neon soft minimal brutalist synth"
                    description: I18n.t("Pin the kind of look to roll, or leave it on Any.")
                }
                Segmented {
                    current: themes.rollStyle
                    onPicked: v => themes.rollStyle = v
                    options: [{ label: I18n.t("Any"), value: "" }, { label: I18n.t("Glass"), value: "glass" }, { label: "Neon", value: "neon" },
                              { label: I18n.t("Soft"), value: "soft" }, { label: I18n.t("Minimal"), value: "minimal" },
                              { label: "Brutalist", value: "brutal" }, { label: "Synth", value: "synth" }]
                }
                SettingRow {
                    label: I18n.t("Color"); keywords: "random theme color colour hue red orange yellow green teal blue purple pink"
                    description: I18n.t("Steer the wallpaper, and so the accent colors, toward one hue, or leave it on Any.")
                }
                Segmented {
                    current: themes.rollColor
                    onPicked: v => themes.rollColor = v
                    options: [{ label: I18n.t("Any"), value: "" }, { label: I18n.t("Red"), value: "red" }, { label: I18n.t("Orange"), value: "orange" },
                              { label: I18n.t("Yellow"), value: "yellow" }, { label: I18n.t("Green"), value: "green" }, { label: I18n.t("Teal"), value: "teal" },
                              { label: I18n.t("Blue"), value: "blue" }, { label: I18n.t("Purple"), value: "purple" }, { label: I18n.t("Pink"), value: "pink" }]
                }
            }
            SettingSection {
                title: I18n.t("Theme options")
                SettingRow {
                    label: I18n.t("Let themes set a screen shader"); keywords: "shader screen filter crt bloom duotone aberration themes global"
                    description: I18n.t("Off: applying or rolling a theme never changes the screen shader. Whatever shader you chose on the Color & Display page stays.")
                    Toggle { checked: root.cfg.themeShaders; onToggled: v => Settings.set("themeShaders", v) }
                }
            }
            SettingSection {
                title: I18n.t("Built-in themes")
                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    columnSpacing: 10
                    rowSpacing: 10
                    Repeater {
                        model: Presets.builtins
                        ThemeCard {}
                    }
                }
            }
            SettingSection {
                title: I18n.t("Share themes")
                SettingRow {
                    label: I18n.t("Import a theme pack"); keywords: "pdtheme import share download theme pack"
                    description: themes.shareMsg || I18n.t("Enter the path of a .pdtheme file. Packs can only carry visual settings: never keybinds or commands.")
                    SettingText {
                        placeholder: "~/Downloads/theme.pdtheme"
                        onSubmitted: t => { const r = Presets.importPack(t); themes.shareMsg = r === "ok" ? "󰄬 Importing… you'll get a notification" : "Not imported: " + r; }
                    }
                }
                SettingRow {
                    label: I18n.t("Export a theme"); keywords: "pdtheme export share save theme pack"
                    description: I18n.t("Type the theme's name, then the file to write, and press Enter.")
                    ColumnLayout {
                        spacing: 6
                        SettingText { placeholder: I18n.t("Theme name (e.g. Frosted Glass)"); text: themes.exportName; onSubmitted: t => themes.exportName = t }
                        SettingText {
                            placeholder: "~/MyTheme.pdtheme"
                            onSubmitted: t => { const r = Presets.exportPack(themes.exportName, t, themes.bundleWall, themes.rights);
                                                themes.shareMsg = r === "ok" ? "󰄬 Exporting… you'll get a notification" : "Not exported: " + r; }
                        }
                    }
                }
                SettingRow {
                    label: I18n.t("Include the wallpaper")
                    description: I18n.t("Only if you have the right to share it (your own work, or its license allows it). Otherwise the pack carries settings only, which is the safe default.")
                    Toggle { checked: themes.bundleWall; onToggled: v => themes.bundleWall = v }
                }
                SettingRow {
                    visible: themes.bundleWall
                    label: I18n.t("Rights statement")
                    description: I18n.t("Recorded in the pack, e.g. “my own render” or “CC0”.")
                    SettingText { placeholder: I18n.t("I have the right to share this because…"); text: themes.rights; onSubmitted: t => themes.rights = t }
                }
            }
            SettingSection {
                title: I18n.t("Theme other apps")
                SettingRow {
                    label: "btop"; keywords: "app theme matugen btop"
                    description: I18n.t("Off by default. Writes only colour files into the app's own folder: ~/.config/btop/themes/palettedesk.theme (pick it in btop's options).")
                    Toggle { checked: Settings.appThemeOn("btop") && root.cfg.appThemes !== ""; onToggled: v => Settings.setAppTheme("btop", v) }
                }
                SettingRow {
                    label: I18n.t("Dark mode for GTK / libadwaita apps"); keywords: "app theme matugen gtk"
                    description: I18n.t("Sets the system dark-mode preference (gsettings). Colours themselves already come from GTK CSS.")
                    Toggle { checked: Settings.appThemeOn("gtk") && root.cfg.appThemes !== ""; onToggled: v => Settings.setAppTheme("gtk", v) }
                }
                SettingRow {
                    label: I18n.t("Dark mode for Qt 6 apps"); keywords: "qt qt6 qt6ct dark theme palette tmavy motiv"
                    description: I18n.t("Use a dark palette in native Qt 6 and KDE apps. Reopen the apps to see the change.")
                    Toggle { checked: root.cfg.qtDarkMode; onToggled: v => Settings.set("qtDarkMode", v) }
                }
                SettingRow {
                    label: "VS Code"; keywords: "app theme matugen vscode"
                    description: I18n.t("Writes a PaletteDesk colour theme into ~/.vscode/extensions; select it once in VS Code.")
                    Toggle { checked: Settings.appThemeOn("vscode") && root.cfg.appThemes !== ""; onToggled: v => Settings.setAppTheme("vscode", v) }
                }
                SettingRow {
                    label: "Vesktop / Discord"; keywords: "app theme matugen vesktop"
                    description: "Writes ~/.config/vesktop/themes/palettedesk.theme.css; enable it in Vesktop's settings."
                    Toggle { checked: Settings.appThemeOn("vesktop") && root.cfg.appThemes !== ""; onToggled: v => Settings.setAppTheme("vesktop", v) }
                }
                SettingRow {
                    label: "Spotify (spicetify)"; keywords: "app theme matugen spicetify"
                    description: I18n.t("Writes a PaletteDesk colour scheme into spicetify's Themes folder; needs spicetify.")
                    Toggle { checked: Settings.appThemeOn("spicetify") && root.cfg.appThemes !== ""; onToggled: v => Settings.setAppTheme("spicetify", v) }
                }
            }
            SettingSection {
                title: I18n.t("Your themes")
                SettingRow {
                    label: I18n.t("Save current look as a theme")
                    keywords: "preset presets layout style rice profile save custom own look"
                    description: themes.saveMsg || I18n.t("Keeps the current wallpaper and every visual setting. Type a name and press Enter; an existing name is overwritten.")
                    SettingText {
                        placeholder: I18n.t("Theme name")
                        onSubmitted: t => {
                            const r = Presets.saveCurrent(t);
                            themes.saveMsg = r === "ok" ? "󰄬 Saved “" + t.trim() + "”" : "Not saved: " + r;
                        }
                    }
                }
                GridLayout {
                    Layout.fillWidth: true
                    visible: Presets.user.length > 0
                    columns: 3
                    columnSpacing: 10
                    rowSpacing: 10
                    Repeater {
                        model: Presets.user
                        ThemeCard {}
                    }
                    // keep cards the same width as above when there are fewer than three
                    Repeater {
                        model: Math.max(0, 3 - Presets.user.length)
                        Item { Layout.fillWidth: true; Layout.preferredWidth: 10 }
                    }
                }
            }
        }
    }

    Component {
        id: colorPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Color & Display")
                subtitle: I18n.t("Adjust how the whole screen looks, like a monitor's picture menu. Applies live to everything, including games and videos.")
                keys: ["adjBrightness", "adjContrast", "adjSaturation", "adjVibrance", "adjGamma", "adjHue", "adjRed", "adjGreen", "adjBlue", "adjBlacklight", "adjBlack", "adjVignette", "adjGrain", "adjSharpen", "screenShader", "nightLight", "nightTemp"]
            }
            SettingSection {
                title: I18n.t("Picture")
                SettingRow {
                    label: I18n.t("Brightness"); keywords: "brightness light dark exposure"
                    description: I18n.t("Lifts or lowers everything on screen.")
                    ValueSlider { from: -0.3; to: 0.3; stepSize: 0.01; displayScale: 100; suffix: ""; value: root.cfg.adjBrightness; onMoved: v => Settings.set("adjBrightness", v) }
                }
                SettingRow {
                    label: I18n.t("Black level"); keywords: "black level blacks oled deep blacks crush shadows dark tones black point"
                    description: I18n.t("Higher pushes dark tones to pure black, like an OLED screen. Lower lifts the blacks to gray.")
                    ValueSlider { from: -0.1; to: 0.3; stepSize: 0.01; displayScale: 100; suffix: "%"; value: root.cfg.adjBlack; onMoved: v => Settings.set("adjBlack", v) }
                }
                SettingRow {
                    label: I18n.t("Contrast"); keywords: "contrast punch"
                    description: I18n.t("Separates lights from darks.")
                    ValueSlider { from: 0.6; to: 1.6; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.adjContrast; onMoved: v => Settings.set("adjContrast", v) }
                }
                SettingRow {
                    label: I18n.t("Saturation"); keywords: "saturation color colour vivid vibrancy intensity"
                    description: I18n.t("0% is black and white, 100% is normal.")
                    ValueSlider { from: 0; to: 2; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.adjSaturation; onMoved: v => Settings.set("adjSaturation", v) }
                }
                SettingRow {
                    label: I18n.t("Vibrance"); keywords: "vibrance vibrant smart saturation"
                    description: I18n.t("Boosts dull colors more than already vivid ones, so skin and skies stay natural.")
                    ValueSlider { from: 0; to: 1; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.adjVibrance; onMoved: v => Settings.set("adjVibrance", v) }
                }
                SettingRow {
                    label: "Gamma"; keywords: "gamma midtones"
                    description: I18n.t("Brightens or darkens the midtones without clipping.")
                    ValueSlider { from: 0.6; to: 1.8; stepSize: 0.02; value: root.cfg.adjGamma; onMoved: v => Settings.set("adjGamma", v) }
                }
                SettingRow {
                    label: I18n.t("Hue shift"); keywords: "hue rotate tint color wheel"
                    description: I18n.t("Rotates every color around the color wheel.")
                    ValueSlider { from: -180; to: 180; stepSize: 5; suffix: "°"; value: root.cfg.adjHue; onMoved: v => Settings.set("adjHue", v) }
                }
            }
            ScreenFinishSection {}
            SettingSection {
                title: I18n.t("Black light")
                SettingRow {
                    label: I18n.t("Black light"); keywords: "blacklight black light uv ultraviolet purple violet neon glow rave dark"
                    description: I18n.t("A UV-lamp look: dark violet shadows and glowing neon colors. 0% is off.")
                    ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.adjBlacklight; onMoved: v => Settings.set("adjBlacklight", v) }
                }
            }
            SettingSection {
                title: I18n.t("Color balance")
                SettingRow {
                    label: I18n.t("Red balance"); keywords: "color balance white point rgb red channel"
                    ValueSlider { from: 0.6; to: 1.4; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.adjRed; onMoved: v => Settings.set("adjRed", v) }
                }
                SettingRow {
                    label: I18n.t("Green balance"); keywords: "color balance white point rgb green channel"
                    ValueSlider { from: 0.6; to: 1.4; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.adjGreen; onMoved: v => Settings.set("adjGreen", v) }
                }
                SettingRow {
                    label: I18n.t("Blue balance"); keywords: "color balance white point rgb blue channel"
                    ValueSlider { from: 0.6; to: 1.4; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.adjBlue; onMoved: v => Settings.set("adjBlue", v) }
                }
            }
            SettingSection {
                title: I18n.t("Night light")
                SettingRow {
                    label: I18n.t("Warm the screen"); keywords: "night light blue light filter hyprsunset color temperature"
                    description: I18n.t("Needs the hyprsunset package")
                    Toggle { checked: root.cfg.nightLight; onToggled: v => Settings.set("nightLight", v) }
                }
                SettingRow {
                    label: I18n.t("Color temperature")
                    description: I18n.t("Lower is warmer")
                    ValueSlider { from: 2000; to: 6500; stepSize: 100; suffix: " K"; value: root.cfg.nightTemp; onMoved: v => Settings.set("nightTemp", v) }
                }
            }
            SettingSection {
                title: I18n.t("Special effect")
                SettingRow {
                    label: I18n.t("Effect"); keywords: "shader grayscale sepia crt invert colorblind filter"
                    description: I18n.t("Combines with the adjustments above. Uses a little more power and turns off direct scanout (fullscreen games).")
                    Flow {
                        width: 440; spacing: 6
                        Repeater {
                            model: Settings.shaderList
                            Rectangle {
                                required property var modelData
                                readonly property bool sel: root.cfg.screenShader === modelData.id
                                width: chipText.implicitWidth + 24; height: 30; radius: 15
                                color: sel ? Theme.primary : Theme.alpha(Theme.surfaceContainerHigh, 0.7)
                                Text { id: chipText; anchors.centerIn: parent; text: parent.modelData.label; color: parent.sel ? Theme.textOnPrimary : Theme.text
                                       font.family: Theme.font; font.pixelSize: Theme.fontSize - 1 }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Settings.set("screenShader", parent.modelData.id) }
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: appearancePage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Appearance")
                subtitle: I18n.t("Display scale and how the shell's glass panels look. Blur strength is on the Blur page.")
                keys: ["uiLanguage", "monitorScale", "barOpacity", "panelOpacity", "terminalOpacity", "shellRadius", "fontSize", "fontFamily", "popupZoom", "shellAnimScale", "animLauncher", "animControlCenter", "animNotifs", "animPopups", "glassGrain", "glassInner", "lookCursorSize", "lookCursorTheme"]
            }
            SettingSection {
                title: I18n.t("Language")
                SettingRow {
                    label: I18n.t("Interface language")
                    keywords: "language locale translation english czech cestina jazyk"
                }
                Segmented {
                    current: root.cfg.uiLanguage
                    onPicked: v => Settings.set("uiLanguage", v)
                    options: [{ label: I18n.t("System default"), value: "system" },
                              { label: "Čeština", value: "cs" }, { label: "English", value: "en" }]
                }
            }
            SettingSection {
                title: I18n.t("Display")
                SettingRow {
                    label: I18n.t("Display scale")
                    keywords: "zoom zoomed big small dpi hidpi resolution size ui scaling"
                    description: I18n.t("How big everything is. Lower = more room on screen. Auto picks 150% on this laptop, which feels zoomed in.")
                }
                Segmented {
                    current: root.cfg.monitorScale
                    onPicked: v => Settings.set("monitorScale", v)
                    options: [{ label: "100%", value: 1 }, { label: "125%", value: 1.25 }, { label: "150%", value: 1.5 },
                              { label: "175%", value: 1.75 }, { label: "200%", value: 2 }, { label: I18n.t("Auto"), value: 0 }]
                }
            }
            SettingSection {
                title: I18n.t("Transparency")
                SettingRow {
                    label: I18n.t("Bar opacity")
                    description: I18n.t("Lower = more see-through glass")
                    ValueSlider { from: 0.05; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.barOpacity; onMoved: v => Settings.set("barOpacity", v) }
                }
                SettingRow {
                    label: I18n.t("Popup opacity")
                    description: I18n.t("Control center, launcher, menus, notifications")
                    ValueSlider { from: 0.2; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.panelOpacity; onMoved: v => Settings.set("panelOpacity", v) }
                }
                SettingRow {
                    label: I18n.t("Terminal opacity")
                    description: I18n.t("kitty background (applies to newly opened windows)")
                    ValueSlider { from: 0.3; to: 1; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.terminalOpacity; onMoved: v => Settings.set("terminalOpacity", v) }
                }
            }
            SettingSection {
                title: I18n.t("Shape & text")
                SettingRow {
                    label: I18n.t("Shell corner radius")
                    description: I18n.t("Bar and popups. Window corners are on the Windows page.")
                    ValueSlider { from: 0; to: 24; stepSize: 1; suffix: " px"; value: root.cfg.shellRadius; onMoved: v => Settings.set("shellRadius", v) }
                }
                SettingRow {
                    label: I18n.t("Font size")
                    ValueSlider { from: 10; to: 18; stepSize: 1; suffix: " px"; value: root.cfg.fontSize; onMoved: v => Settings.set("fontSize", v) }
                }
                SettingRow {
                    label: I18n.t("Font"); keywords: "typeface family"
                    description: I18n.t("Any installed family. Use a Nerd Font or the icons turn into boxes.")
                    SettingText { text: root.cfg.fontFamily; placeholder: "JetBrainsMono Nerd Font"; onSubmitted: t => Settings.set("fontFamily", t.trim() || "JetBrainsMono Nerd Font") }
                }
            }
            GlassCursorSections { Layout.fillWidth: true }
            SettingSection {
                title: I18n.t("Popup motion")
                SettingRow {
                    label: I18n.t("Zoom popups in")
                    description: I18n.t("Launcher, control center and this panel grow slightly as they open. Off = plain fade.")
                    Toggle { checked: root.cfg.popupZoom; onToggled: v => Settings.set("popupZoom", v) }
                }
                SettingRow {
                    label: I18n.t("Popup animation length")
                    description: I18n.t("Below 1× is snappier, above is more relaxed")
                    ValueSlider { from: 0.3; to: 2; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.shellAnimScale; onMoved: v => Settings.set("shellAnimScale", v) }
                }
            }
            SettingSection {
                title: I18n.t("Individual popups")
                SettingRow {
                    label: I18n.t("Per-popup animation length")
                    description: I18n.t("Multiplies the overall length above. Below 1× is faster, above is slower.")
                }
                SettingRow {
                    label: I18n.t("Launcher"); keywords: "launcher app menu dock speed slow fast duration"
                    description: I18n.t("Opening, closing and the bottom-dock slide")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animLauncher; onMoved: v => Settings.set("animLauncher", v) }
                }
                SettingRow {
                    label: I18n.t("Control center"); keywords: "control center quick settings speed slow fast duration"
                    description: I18n.t("Zoom in/out and the Wi-Fi / Bluetooth list")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animControlCenter; onMoved: v => Settings.set("animControlCenter", v) }
                }
                SettingRow {
                    label: I18n.t("Notifications"); keywords: "notification toast popup speed slow fast duration"
                    description: I18n.t("Toasts sliding in and out")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animNotifs; onMoved: v => Settings.set("animNotifs", v) }
                }
                SettingRow {
                    label: I18n.t("Other popups"); keywords: "settings wallpaper clipboard power menu speed slow fast duration"
                    description: I18n.t("This panel, wallpaper picker, clipboard, power menu, …")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animPopups; onMoved: v => Settings.set("animPopups", v) }
                }
            }
        }
    }

    Component {
        id: wallpaperPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Wallpaper & Colors")
                subtitle: I18n.t("The whole desktop is themed from the wallpaper with Material You colors.")
                keys: ["colorScheme", "colorMode", "colorContrast", "colorSeed", "colorSourceIndex", "lookSaturation", "lookLightness", "lookHueShift", "lookTint", "lookTintAmount", "lookAccent", "wallBlur", "wallBrightness", "wallSaturation", "wallContrast", "wallTint", "wallTintAmount", "wallVignette", "wallGrain", "parallaxEnabled", "parallaxStrength", "animatedWallpapers", "pauseOnBattery", "pauseWhenFullscreen", "wallCrispPixels", "albumWallpaper", "albumWallStyle", "albumWallKeepPaused", "albumVisualizer", "albumVizStyle", "albumVizColor", "albumVizBars", "albumVizOpacity", "albumVizHeight"]
            }
            SettingSection {
                title: I18n.t("Current wallpaper")
                ClippingRectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 190
                    radius: 12
                    color: Theme.surfaceContainer
                    Image {
                        anchors.fill: parent
                        source: Theme.wallpaperStill ? "file://" + Theme.wallpaperStill : ""
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 900
                        asynchronous: true
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        Layout.fillWidth: true
                        text: Theme.albumActive ? I18n.t("󰎆  Album cover · ") + (Media.player?.trackTitle || I18n.t("now playing"))
                                                : Theme.wallpaper.split("/").pop()
                        elide: Text.ElideMiddle
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize - 2
                    }
                    ActionButton {
                        text: I18n.t("󰒝  Random")
                        onClicked: Quickshell.execDetached([Quickshell.shellDir + "/scripts/set-wallpaper.sh"])
                    }
                    ActionButton {
                        primary: true
                        text: I18n.t("󰸉  Choose…")
                        onClicked: { Globals.settingsOpen = false; Quickshell.execDetached(["qs", "ipc", "call", "wallpaper", "toggle"]); }
                    }
                }
            }
            SettingSection {
                title: I18n.t("Album cover")
                SettingRow {
                    label: I18n.t("Album cover wallpaper"); keywords: "music song track art artwork dynamic spotify now playing media cover"
                    description: I18n.t("While music plays, the cover of the current track becomes the wallpaper and every color follows it. Your own wallpaper comes back when the music stops.")
                    Toggle { checked: root.cfg.albumWallpaper; onToggled: v => Settings.set("albumWallpaper", v) }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper
                    label: I18n.t("Cover style"); keywords: "album blur fill crop"
                    description: I18n.t("Floating = the whole cover over a blurred copy of itself. Fill = the cover stretched across the screen (edges are cropped).")
                    Segmented {
                        current: root.cfg.albumWallStyle
                        onPicked: v => Settings.set("albumWallStyle", v)
                        options: [{ value: "cover", label: I18n.t("Floating") }, { value: "fill", label: I18n.t("Fill") }]
                    }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper
                    label: I18n.t("Keep while paused"); keywords: "album pause stop"
                    description: I18n.t("Off = go back to your wallpaper as soon as playback pauses")
                    Toggle { checked: root.cfg.albumWallKeepPaused; onToggled: v => Settings.set("albumWallKeepPaused", v) }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper
                    label: I18n.t("Visualizer"); keywords: "audio music spectrum bars cava equalizer wave dots sound reactive"
                    description: I18n.t("Animated audio bars behind your windows, reacting to whatever is playing")
                    Toggle { checked: root.cfg.albumVisualizer; onToggled: v => Settings.set("albumVisualizer", v) }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper && root.cfg.albumVisualizer
                    label: I18n.t("Visualizer style"); keywords: "spectrum bars mirror wave dots"
                    description: I18n.t("Mirrored puts the bass in the middle")
                    Segmented {
                        current: root.cfg.albumVizStyle
                        onPicked: v => Settings.set("albumVizStyle", v)
                        options: [{ value: "bars", label: I18n.t("Bars") }, { value: "mirror", label: I18n.t("Mirrored") },
                                  { value: "wave", label: I18n.t("Wave") }, { value: "dots", label: I18n.t("Dots") }]
                    }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper && root.cfg.albumVisualizer
                    label: I18n.t("Visualizer color")
                    description: I18n.t("Always taken from the cover's colors")
                    Segmented {
                        current: root.cfg.albumVizColor
                        onPicked: v => Settings.set("albumVizColor", v)
                        options: [{ value: "accent", label: I18n.t("Accent") }, { value: "gradient", label: I18n.t("Gradient") }, { value: "light", label: I18n.t("Light") }]
                    }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper && root.cfg.albumVisualizer
                    label: "Detail"; keywords: "bars count resolution"
                    description: I18n.t("How many bars")
                    Segmented {
                        current: root.cfg.albumVizBars
                        onPicked: v => Settings.set("albumVizBars", v)
                        options: [{ value: 24, label: I18n.t("Few") }, { value: 48, label: I18n.t("Normal") }, { value: 80, label: I18n.t("Many") }]
                    }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper && root.cfg.albumVisualizer
                    label: I18n.t("Height")
                    description: I18n.t("How tall it can grow, as a share of the screen")
                    ValueSlider { from: 0.1; to: 0.6; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.albumVizHeight; onMoved: v => Settings.set("albumVizHeight", v) }
                }
                SettingRow {
                    visible: root.cfg.albumWallpaper && root.cfg.albumVisualizer
                    label: I18n.t("Opacity")
                    ValueSlider { from: 0.2; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.albumVizOpacity; onMoved: v => Settings.set("albumVizOpacity", v) }
                }
            }
            SettingSection {
                title: I18n.t("Parallax")
                SettingRow {
                    label: I18n.t("Workspace parallax")
                    description: I18n.t("The wallpaper slides a little as you move between workspaces")
                    Toggle { checked: root.cfg.parallaxEnabled; onToggled: v => Settings.set("parallaxEnabled", v) }
                }
                SettingRow {
                    visible: root.cfg.parallaxEnabled
                    label: I18n.t("Strength")
                    description: I18n.t("How far it travels from the first to the last workspace")
                    ValueSlider { from: 0.04; to: 0.4; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.parallaxStrength; onMoved: v => Settings.set("parallaxStrength", v) }
                }
            }
            SettingSection {
                title: I18n.t("Animated wallpapers")
                Text {
                    Layout.fillWidth: true
                    text: I18n.t("GIFs and videos (mp4, webm, mkv, mov) are supported. Find them under Animated in the picker. Colors come from a frame of the animation.")
                    wrapMode: Text.Wrap
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize - 2
                }
                SettingRow {
                    label: I18n.t("Play animations")
                    description: I18n.t("Off = show a still frame (saves battery and GPU)")
                    Toggle { checked: root.cfg.animatedWallpapers; onToggled: v => Settings.set("animatedWallpapers", v) }
                }
                SettingRow {
                    label: I18n.t("Pause on battery")
                    Toggle { checked: root.cfg.pauseOnBattery; onToggled: v => Settings.set("pauseOnBattery", v) }
                }
                SettingRow {
                    label: I18n.t("Pause under fullscreen windows")
                    description: I18n.t("No point animating what you can't see")
                    Toggle { checked: root.cfg.pauseWhenFullscreen; onToggled: v => Settings.set("pauseWhenFullscreen", v) }
                }
                SettingRow {
                    label: I18n.t("Crisp pixel art"); keywords: "blurry sharp nearest pixelated low resolution upscale"
                    description: I18n.t("Wallpapers stretched 2x or more (pixel art, small GIFs) keep hard pixel edges instead of going blurry")
                    Toggle { checked: root.cfg.wallCrispPixels; onToggled: v => Settings.set("wallCrispPixels", v) }
                }
            }
            SettingSection {
                title: I18n.t("Palette")
                Row {
                    spacing: 8
                    Repeater {
                        model: [
                            { c: Theme.primary, n: "Primary" }, { c: Theme.secondary, n: "Secondary" },
                            { c: Theme.tertiary, n: "Tertiary" }, { c: Theme.primaryContainer, n: "Container" },
                            { c: Theme.surfaceContainerHigh, n: "Surface" }, { c: Theme.error, n: "Error" },
                        ]
                        Column {
                            required property var modelData
                            spacing: 4
                            Rectangle {
                                width: 64; height: 36; radius: 10
                                color: parent.modelData.c
                                border.width: 1
                                border.color: Theme.alpha(Theme.outline, 0.3)
                                Behavior on color { ColorAnimation { duration: 400 } }
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: parent.modelData.n
                                color: Theme.subtext
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize - 3
                            }
                        }
                    }
                }
                SettingRow {
                    label: I18n.t("Color style")
                    description: I18n.t("How colors are extracted from the wallpaper. Re-themes everything.")
                }
                Segmented {
                    Layout.fillWidth: true
                    current: root.cfg.colorScheme
                    onPicked: v => Settings.set("colorScheme", v)
                    options: [
                        { label: I18n.t("Tonal spot"), value: "scheme-tonal-spot" },
                        { label: I18n.t("Vibrant"), value: "scheme-vibrant" },
                        { label: I18n.t("Expressive"), value: "scheme-expressive" },
                        { label: I18n.t("Fidelity"), value: "scheme-fidelity" },
                        { label: I18n.t("Content"), value: "scheme-content" },
                        { label: I18n.t("Rainbow"), value: "scheme-rainbow" },
                        { label: I18n.t("Fruit salad"), value: "scheme-fruit-salad" },
                        { label: I18n.t("Neutral"), value: "scheme-neutral" },
                        { label: I18n.t("Monochrome"), value: "scheme-monochrome" },
                    ]
                }
            }
            ColorLookSections { Layout.fillWidth: true }
        }
    }

    Component {
        id: blurPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Blur")
                subtitle: I18n.t("Frosted glass behind the bar, popups, menus and translucent windows.")
                keys: ["blurEnabled", "blurSize", "blurPasses", "blurBrightness", "blurVibrancy", "blurNoise", "blurPopups", "blurXray",
                       "blurContrast", "blurVibrancyDarkness", "blurSpecial", "blurNewOptimizations", "blurIgnoreOpacity", "blurPopupsAlpha", "blurInputMethods"]
            }
            SettingSection {
                title: I18n.t("Strength")
                SettingRow {
                    label: I18n.t("Enable blur")
                    Toggle { checked: root.cfg.blurEnabled; onToggled: v => Settings.set("blurEnabled", v) }
                }
                SettingRow {
                    label: I18n.t("Blur radius"); keywords: "size strength amount"
                    description: I18n.t("How far each pass spreads")
                    ValueSlider { from: 1; to: 20; stepSize: 1; value: root.cfg.blurSize; onMoved: v => Settings.set("blurSize", v) }
                }
                SettingRow {
                    label: I18n.t("Passes"); keywords: "quality strength iterations"
                    description: I18n.t("More passes = stronger, smoother blur, but more GPU work")
                    ValueSlider { from: 1; to: 6; stepSize: 1; value: root.cfg.blurPasses; onMoved: v => Settings.set("blurPasses", v) }
                }
            }
            SettingSection {
                title: I18n.t("Look")
                SettingRow {
                    label: I18n.t("Brightness")
                    description: I18n.t("Below 1 darkens the glass so text stays readable")
                    ValueSlider { from: 0.5; to: 1.3; stepSize: 0.05; decimals: 2; value: root.cfg.blurBrightness; onMoved: v => Settings.set("blurBrightness", v) }
                }
                SettingRow {
                    label: I18n.t("Vibrancy")
                    description: I18n.t("Boosts wallpaper colors seen through the blur")
                    ValueSlider { from: 0; to: 1; stepSize: 0.05; decimals: 2; value: root.cfg.blurVibrancy; onMoved: v => Settings.set("blurVibrancy", v) }
                }
                SettingRow {
                    label: I18n.t("Grain"); keywords: "noise banding dither"
                    description: I18n.t("Faint noise that hides color banding")
                    ValueSlider { from: 0; to: 0.1; stepSize: 0.005; decimals: 3; value: root.cfg.blurNoise; onMoved: v => Settings.set("blurNoise", v) }
                }
                SettingRow {
                    label: I18n.t("Contrast")
                    ValueSlider { from: 0.5; to: 1.8; stepSize: 0.05; decimals: 2; value: root.cfg.blurContrast; onMoved: v => Settings.set("blurContrast", v) }
                }
                SettingRow {
                    label: I18n.t("Vibrancy in dark areas")
                    description: I18n.t("How much vibrancy also boosts darker colors")
                    ValueSlider { from: 0; to: 1; stepSize: 0.05; decimals: 2; value: root.cfg.blurVibrancyDarkness; onMoved: v => Settings.set("blurVibrancyDarkness", v) }
                }
            }
            SettingSection {
                title: I18n.t("Where")
                SettingRow {
                    label: I18n.t("Blur menus and dropdowns")
                    Toggle { checked: root.cfg.blurPopups; onToggled: v => Settings.set("blurPopups", v) }
                }
                SettingRow {
                    label: "X-ray"; keywords: "performance fast wallpaper"
                    description: I18n.t("Floating windows blur only the wallpaper, not windows behind them. Faster.")
                    Toggle { checked: root.cfg.blurXray; onToggled: v => Settings.set("blurXray", v) }
                }
                SettingRow {
                    label: I18n.t("Blur behind the scratchpad")
                    description: I18n.t("Frosts the desktop when the special workspace (SUPER+S) is open")
                    Toggle { checked: root.cfg.blurSpecial; onToggled: v => Settings.set("blurSpecial", v) }
                }
            }
            BlurExtraSection { Layout.fillWidth: true }
        }
    }

    Component {
        id: windowsPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Windows")
                subtitle: I18n.t("Spacing, borders, snapping and window effects. The tiling layout is on the Layouts page.")
                keys: ["gapsIn", "gapsOut", "borderSize", "rounding", "activeOpacity", "inactiveOpacity", "dimInactive", "dimStrength", "shadowEnabled", "shadowRange", "drawTerminal", "drawTerminalCommand",
                       "roundingPower", "fullscreenOpacity", "dimSpecial", "shadowRenderPower", "shadowOffsetY", "resizeOnBorder", "borderGrabArea", "snapEnabled", "snapGap", "groupbarEnabled",
                       "borderStyle", "borderAngle", "borderCustomA", "borderCustomB", "borderOpacity", "borderInactiveStyle", "borderPartOfWindow", "shadowColorMode", "shadowOpacity", "shadowSharp", "shadowScale",
                       "glowEnabled", "glowRange", "glowPower", "glowColorMode", "glowCustom", "glowOpacity", "gapsWorkspaces", "floatGaps", "groupbarAccent", "groupbarHeight", "groupbarFontSize",
                       "groupbarRounding", "groupbarGradients", "groupbarTitles", "groupbarIndicator", "groupbarGaps", "groupbarBlur"]
            }
            SettingSection {
                title: I18n.t("Draw a terminal")
                SettingRow {
                    label: "SUPER + drag on the desktop"
                    description: I18n.t("Sketch a rectangle on an empty spot to open a floating terminal right there. SUPER+SHIFT+Enter works anywhere.")
                    Toggle { checked: root.cfg.drawTerminal; onToggled: v => Settings.set("drawTerminal", v) }
                }
                SettingRow {
                    label: I18n.t("Command")
                    description: I18n.t("What to launch, e.g. kitty  or  kitty -e btop")
                    SettingText { text: root.cfg.drawTerminalCommand; placeholder: "kitty"; onSubmitted: t => Settings.set("drawTerminalCommand", t.trim() || "kitty") }
                }
            }
            SettingSection {
                title: I18n.t("Spacing")
                SettingRow {
                    label: I18n.t("Gaps between windows")
                    ValueSlider { from: 0; to: 30; stepSize: 1; suffix: " px"; value: root.cfg.gapsIn; onMoved: v => Settings.set("gapsIn", v) }
                }
                SettingRow {
                    label: I18n.t("Gaps around the screen edge")
                    description: I18n.t("The bar's margin follows this too")
                    ValueSlider { from: 0; to: 40; stepSize: 1; suffix: " px"; value: root.cfg.gapsOut; onMoved: v => Settings.set("gapsOut", v) }
                }
            }
            SettingSection {
                title: I18n.t("Borders")
                SettingRow {
                    label: I18n.t("Border width")
                    ValueSlider { from: 0; to: 6; stepSize: 1; suffix: " px"; value: root.cfg.borderSize; onMoved: v => Settings.set("borderSize", v) }
                }
                SettingRow {
                    label: I18n.t("Corner rounding")
                    ValueSlider { from: 0; to: 30; stepSize: 1; suffix: " px"; value: root.cfg.rounding; onMoved: v => Settings.set("rounding", v) }
                }
                SettingRow {
                    label: I18n.t("Corner curve"); keywords: "squircle rounding power smooth"
                    description: I18n.t("2 = circular, higher = smoother squircle corners")
                    ValueSlider { from: 1; to: 10; stepSize: 0.5; decimals: 1; value: root.cfg.roundingPower; onMoved: v => Settings.set("roundingPower", v) }
                }
                SettingRow {
                    label: I18n.t("Resize by dragging borders")
                    description: I18n.t("Grab a window's edge or the gap next to it to resize")
                    Toggle { checked: root.cfg.resizeOnBorder; onToggled: v => Settings.set("resizeOnBorder", v) }
                }
                SettingRow {
                    visible: root.cfg.resizeOnBorder
                    label: I18n.t("Grab area")
                    description: I18n.t("Extra invisible border you can grab")
                    ValueSlider { from: 0; to: 40; stepSize: 1; suffix: " px"; value: root.cfg.borderGrabArea; onMoved: v => Settings.set("borderGrabArea", v) }
                }
            }
            WinLookSections { Layout.fillWidth: true }
            SettingSection {
                title: I18n.t("Floating windows")
                SettingRow {
                    label: I18n.t("Snap to edges")
                    description: I18n.t("Floating windows stick to screen edges and other windows while dragged")
                    Toggle { checked: root.cfg.snapEnabled; onToggled: v => Settings.set("snapEnabled", v) }
                }
                SettingRow {
                    visible: root.cfg.snapEnabled
                    label: I18n.t("Snap distance")
                    ValueSlider { from: 2; to: 50; stepSize: 1; suffix: " px"; value: root.cfg.snapGap; onMoved: v => Settings.set("snapGap", v) }
                }
                SettingRow {
                    label: I18n.t("Group tab bar")
                    description: I18n.t("Tab strip shown above grouped windows")
                    Toggle { checked: root.cfg.groupbarEnabled; onToggled: v => Settings.set("groupbarEnabled", v) }
                }
            }
            SettingSection {
                title: I18n.t("Opacity & dimming")
                SettingRow {
                    label: I18n.t("Focused window opacity")
                    description: I18n.t("Affects the whole window including text")
                    ValueSlider { from: 0.5; to: 1; stepSize: 0.01; displayScale: 100; suffix: "%"; value: root.cfg.activeOpacity; onMoved: v => Settings.set("activeOpacity", v) }
                }
                SettingRow {
                    label: I18n.t("Unfocused window opacity")
                    ValueSlider { from: 0.5; to: 1; stepSize: 0.01; displayScale: 100; suffix: "%"; value: root.cfg.inactiveOpacity; onMoved: v => Settings.set("inactiveOpacity", v) }
                }
                SettingRow {
                    label: I18n.t("Dim unfocused windows")
                    Toggle { checked: root.cfg.dimInactive; onToggled: v => Settings.set("dimInactive", v) }
                }
                SettingRow {
                    visible: root.cfg.dimInactive
                    label: I18n.t("Dim strength")
                    ValueSlider { from: 0.05; to: 0.6; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.dimStrength; onMoved: v => Settings.set("dimStrength", v) }
                }
                SettingRow {
                    label: I18n.t("Fullscreen window opacity")
                    ValueSlider { from: 0.5; to: 1; stepSize: 0.01; displayScale: 100; suffix: "%"; value: root.cfg.fullscreenOpacity; onMoved: v => Settings.set("fullscreenOpacity", v) }
                }
                SettingRow {
                    label: I18n.t("Dim behind the scratchpad"); keywords: "special workspace darken"
                    description: I18n.t("Darkens the workspace under the special workspace")
                    ValueSlider { from: 0; to: 0.8; stepSize: 0.05; displayScale: 100; suffix: "%"; zeroText: "Off"; value: root.cfg.dimSpecial; onMoved: v => Settings.set("dimSpecial", v) }
                }
            }
            SettingSection {
                title: I18n.t("Shadows")
                SettingRow {
                    label: I18n.t("Window shadows")
                    Toggle { checked: root.cfg.shadowEnabled; onToggled: v => Settings.set("shadowEnabled", v) }
                }
                SettingRow {
                    visible: root.cfg.shadowEnabled
                    label: I18n.t("Shadow size")
                    ValueSlider { from: 2; to: 50; stepSize: 1; suffix: " px"; value: root.cfg.shadowRange; onMoved: v => Settings.set("shadowRange", v) }
                }
                SettingRow {
                    visible: root.cfg.shadowEnabled
                    label: I18n.t("Falloff"); keywords: "shadow power sharpness softness"
                    description: I18n.t("1 = soft and wide, 4 = tight and dark")
                    ValueSlider { from: 1; to: 4; stepSize: 1; value: root.cfg.shadowRenderPower; onMoved: v => Settings.set("shadowRenderPower", v) }
                }
                SettingRow {
                    visible: root.cfg.shadowEnabled
                    label: I18n.t("Drop"); keywords: "shadow offset"
                    description: I18n.t("Moves the shadow downward, like light from above")
                    ValueSlider { from: -10; to: 20; stepSize: 1; suffix: " px"; value: root.cfg.shadowOffsetY; onMoved: v => Settings.set("shadowOffsetY", v) }
                }
            }
        }
    }

    Component {
        id: layoutsPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Layouts")
                subtitle: I18n.t("How tiled windows are arranged. Options for the other layouts are kept for when you switch.")
                keys: ["layout", "dwindlePreserveSplit", "dwindleSmartSplit", "dwindleForceSplit", "dwindleSmartResizing",
                       "masterNewStatus", "masterMfact", "masterOrientation", "masterNewOnTop", "scrollColumnWidth", "scrollFullscreenOne"]
            }
            SettingSection {
                title: I18n.t("Tiling layout")
                SettingRow {
                    label: I18n.t("Layout")
                    description: I18n.t("Dwindle splits in a spiral, Master keeps one big window, Scrolling places windows in columns")
                }
                Segmented {
                    current: root.cfg.layout
                    onPicked: v => Settings.set("layout", v)
                    options: [{ label: "Dwindle", value: "dwindle" }, { label: I18n.t("Master"), value: "master" }, { label: I18n.t("Scrolling"), value: "scrolling" }]
                }
            }
            SettingSection {
                visible: root.cfg.layout === "dwindle"
                title: "Dwindle"
                SettingRow {
                    label: I18n.t("New windows split")
                    description: I18n.t("Which side of the focused window a new one goes")
                }
                Segmented {
                    current: root.cfg.dwindleForceSplit
                    onPicked: v => Settings.set("dwindleForceSplit", v)
                    options: [{ label: I18n.t("Toward the mouse"), value: 0 }, { label: I18n.t("Left / top"), value: 1 }, { label: I18n.t("Right / bottom"), value: 2 }]
                }
                SettingRow {
                    label: I18n.t("Smart split")
                    description: I18n.t("Split direction follows exactly where the pointer is over the window")
                    Toggle { checked: root.cfg.dwindleSmartSplit; onToggled: v => Settings.set("dwindleSmartSplit", v) }
                }
                SettingRow {
                    label: I18n.t("Keep split direction")
                    description: I18n.t("A split stays horizontal/vertical even when the window is resized (SUPER+J flips it)")
                    Toggle { checked: root.cfg.dwindlePreserveSplit; onToggled: v => Settings.set("dwindlePreserveSplit", v) }
                }
                SettingRow {
                    label: I18n.t("Smart resizing")
                    description: I18n.t("Resizing moves the edge nearest the pointer")
                    Toggle { checked: root.cfg.dwindleSmartResizing; onToggled: v => Settings.set("dwindleSmartResizing", v) }
                }
            }
            SettingSection {
                visible: root.cfg.layout === "master"
                title: I18n.t("Master")
                SettingRow { label: I18n.t("Master area position") }
                Segmented {
                    current: root.cfg.masterOrientation
                    onPicked: v => Settings.set("masterOrientation", v)
                    options: [{ label: I18n.t("Left"), value: "left" }, { label: I18n.t("Right"), value: "right" }, { label: I18n.t("Top"), value: "top" },
                              { label: I18n.t("Bottom"), value: "bottom" }, { label: I18n.t("Center"), value: "center" }]
                }
                SettingRow {
                    label: I18n.t("Master size")
                    ValueSlider { from: 0.2; to: 0.9; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.masterMfact; onMoved: v => Settings.set("masterMfact", v) }
                }
                SettingRow { label: I18n.t("New windows become") }
                Segmented {
                    current: root.cfg.masterNewStatus
                    onPicked: v => Settings.set("masterNewStatus", v)
                    options: [{ label: I18n.t("Master"), value: "master" }, { label: I18n.t("Stack"), value: "slave" }, { label: I18n.t("Same as focused"), value: "inherit" }]
                }
                SettingRow {
                    label: I18n.t("New windows on top of the stack")
                    Toggle { checked: root.cfg.masterNewOnTop; onToggled: v => Settings.set("masterNewOnTop", v) }
                }
            }
            SettingSection {
                visible: root.cfg.layout === "scrolling"
                title: I18n.t("Scrolling")
                SettingRow {
                    label: I18n.t("Column width")
                    description: I18n.t("Width of a new column, as a share of the screen")
                    ValueSlider { from: 0.2; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.scrollColumnWidth; onMoved: v => Settings.set("scrollColumnWidth", v) }
                }
                SettingRow {
                    label: I18n.t("Lone column fills the screen")
                    Toggle { checked: root.cfg.scrollFullscreenOne; onToggled: v => Settings.set("scrollFullscreenOne", v) }
                }
            }
        }
    }

    Component {
        id: animationsPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Animations")
                subtitle: I18n.t("Window, workspace and border motion. Popup motion is on the Appearance page.")
                keys: ["animationsEnabled", "rotatingBorder", "animScale", "windowAnimStyle", "wsAnimStyle", "borderRotateSpeed", "animateResizes", "animateDrag", "animWinIn", "animWinOut", "animWinMove", "animFade", "animWorkspaces", "animCurve", "animBorderSpeed", "animLayerStyle", "animLayerSpeed", "animWsWrap"]
            }
            SettingSection {
                title: I18n.t("Motion")
                SettingRow {
                    label: I18n.t("Window & workspace animations")
                    description: I18n.t("Turning this off makes everything instant")
                    Toggle { checked: root.cfg.animationsEnabled; onToggled: v => Settings.set("animationsEnabled", v) }
                }
                SettingRow {
                    visible: root.cfg.animationsEnabled
                    label: I18n.t("Animation length")
                    description: I18n.t("Below 1× is snappier, above is slower and floatier")
                    ValueSlider { from: 0.3; to: 2.5; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animScale; onMoved: v => Settings.set("animScale", v) }
                }
            }
            SettingSection {
                visible: root.cfg.animationsEnabled
                title: I18n.t("Individual animations")
                SettingRow {
                    label: I18n.t("Per-animation length")
                    description: I18n.t("Multiplies the overall length above. Below 1× is faster, above is slower.")
                }
                SettingRow {
                    label: I18n.t("Window open"); keywords: "window open spawn speed slow fast duration"
                    description: I18n.t("New windows appearing")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animWinIn; onMoved: v => Settings.set("animWinIn", v) }
                }
                SettingRow {
                    label: I18n.t("Window close"); keywords: "window close speed slow fast duration"
                    description: I18n.t("Windows disappearing")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animWinOut; onMoved: v => Settings.set("animWinOut", v) }
                }
                SettingRow {
                    label: I18n.t("Window move & resize"); keywords: "window move tile speed slow fast duration"
                    description: I18n.t("Tiling layout changes and moving windows")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animWinMove; onMoved: v => Settings.set("animWinMove", v) }
                }
                SettingRow {
                    label: I18n.t("Fades"); keywords: "fade opacity speed slow fast duration"
                    description: I18n.t("Opacity fades (windows, dimming)")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animFade; onMoved: v => Settings.set("animFade", v) }
                }
                SettingRow {
                    label: I18n.t("Workspace switch"); keywords: "workspace switch speed slow fast duration"
                    description: I18n.t("Switching between workspaces")
                    ValueSlider { from: 0.3; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.animWorkspaces; onMoved: v => Settings.set("animWorkspaces", v) }
                }
            }
            AnimFeelSections { Layout.fillWidth: true }
            SettingSection {
                visible: root.cfg.animationsEnabled
                title: I18n.t("Styles")
                SettingRow { label: I18n.t("Windows open with") }
                Segmented {
                    current: root.cfg.windowAnimStyle
                    onPicked: v => Settings.set("windowAnimStyle", v)
                    options: [{ label: I18n.t("Pop in"), value: "popin 80%" }, { label: I18n.t("Big pop"), value: "popin 50%" },
                              { label: I18n.t("Slide"), value: "slide" }, { label: I18n.t("Genie"), value: "gnomed" }]
                }
                SettingRow { label: I18n.t("Workspaces switch with") }
                Segmented {
                    current: root.cfg.wsAnimStyle
                    onPicked: v => Settings.set("wsAnimStyle", v)
                    options: [{ label: I18n.t("Slide + fade"), value: "slidefade 12%" }, { label: I18n.t("Slide"), value: "slide" },
                              { label: I18n.t("Vertical slide"), value: "slidevert" }, { label: I18n.t("Vertical + fade"), value: "slidefadevert 15%" },
                              { label: I18n.t("Fade"), value: "fade" }]
                }
                SettingRow {
                    label: I18n.t("Animate manual resizes")
                    description: I18n.t("Smooth resizing with SUPER+right-drag (can feel laggy)")
                    Toggle { checked: root.cfg.animateResizes; onToggled: v => Settings.set("animateResizes", v) }
                }
                SettingRow {
                    label: I18n.t("Animate window dragging")
                    description: I18n.t("Windows trail slightly behind the pointer while moved")
                    Toggle { checked: root.cfg.animateDrag; onToggled: v => Settings.set("animateDrag", v) }
                }
            }
            SettingSection {
                title: I18n.t("Border")
                SettingRow {
                    label: I18n.t("Rotating border gradient"); keywords: "border animation spin"
                    description: I18n.t("Slowly spins the active window's border colors. Runs continuously; turn off to save battery.")
                    Toggle { checked: root.cfg.rotatingBorder; onToggled: v => Settings.set("rotatingBorder", v) }
                }
                SettingRow {
                    visible: root.cfg.rotatingBorder
                    label: I18n.t("Time per rotation"); keywords: "border speed spin"
                    description: I18n.t("Higher = slower spin")
                    ValueSlider { from: 10; to: 100; stepSize: 5; suffix: " ds"; value: root.cfg.borderRotateSpeed; onMoved: v => Settings.set("borderRotateSpeed", v) }
                }
            }
        }
    }

    // ---- bar layout helpers ----
    function openModuleSettings(id) {
        const q = ({ workspaces: "workspaces", clock: "clock", media: "media", lyrics: "lyrics", record: "recording",
                     stats: "cpu", tray: "tray", status: "status", launcher: "launcher", power: "power", title: I18n.t("title"), kbd: "keyboard" })[id];
        if (!q) return;
        root.query = q;
        const r = root.results[0];
        if (r) root.openResult(r);
    }

    Component {
        id: barPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Bar")
                subtitle: I18n.t("Position, style, layout and every module. Changes show live.")
                keys: ["barPosition", "barStyle", "barHeight", "barFollowGaps", "barMargin", "barOpacity", "barVibrancy",
                       "barBorder", "barShadow", "barSheen", "chipStyle", "chipShape", "barLayout",
                       "wsCount", "wsStyle", "wsShowEmpty", "wsOpacity", "wsActiveOpacity", "clock24h", "clockSeconds", "showDate", "dateFormat", "clockIcon",
                       "statusBell", "statusNetwork", "statusBluetooth", "statusVolume", "statusBattery", "statusPercent",
                       "statsStyle", "mediaMaxWidth", "mediaBars", "lyricsMaxWidth", "lyricsOffset", "titleMaxWidth",
                       "chipEffect", "chipGlow", "chipAccent", "chipHover", "chipEntrance", "barDensity", "barEdge", "barEdgeWidth", "barDivider", "barFill", "barFlares",
                       "wsIndicator", "wsIcons", "wsColor", "clockLayout", "clockDisplay", "barIconSize", "barIconColor", "batteryStyle", "statsLabels", "statsHeat", "statsWarn",
                       "statusStateColors", "titleStyle", "titleIcon", "trayTint", "trayIconSize"]
            }

            SettingSection {
                title: I18n.t("Position & style")
                SettingRow { label: I18n.t("Position") }
                Segmented {
                    current: root.cfg.barPosition
                    onPicked: v => Settings.set("barPosition", v)
                    options: [{ label: I18n.t("󰁝  Top"), value: "top" }, { label: I18n.t("󰁅  Bottom"), value: "bottom" }]
                }
                SettingRow {
                    label: I18n.t("Style")
                    description: I18n.t("Floating: rounded with a gap · Attached: edge to edge · Islands: no bar, just floating chips")
                }
                Segmented {
                    current: root.cfg.barStyle
                    onPicked: v => Settings.set("barStyle", v)
                    options: [{ label: I18n.t("Floating"), value: "floating" }, { label: I18n.t("Attached"), value: "attached" }, { label: I18n.t("Islands"), value: "islands" }]
                }
                SettingRow {
                    label: I18n.t("Height")
                    ValueSlider { from: 28; to: 56; stepSize: 1; suffix: " px"; value: root.cfg.barHeight; onMoved: v => Settings.set("barHeight", v) }
                }
                SettingRow {
                    visible: root.cfg.barStyle !== "attached"
                    label: I18n.t("Match window gaps")
                    description: I18n.t("Use the screen-edge gap from the Windows page as the bar's margin")
                    Toggle { checked: root.cfg.barFollowGaps; onToggled: v => Settings.set("barFollowGaps", v) }
                }
                SettingRow {
                    visible: root.cfg.barStyle !== "attached" && !root.cfg.barFollowGaps
                    label: I18n.t("Margin")
                    ValueSlider { from: 0; to: 40; stepSize: 1; suffix: " px"; value: root.cfg.barMargin; onMoved: v => Settings.set("barMargin", v) }
                }
            }

            SettingSection {
                title: I18n.t("Look")
                SettingRow {
                    label: I18n.t("Background opacity")
                    ValueSlider { from: 0.05; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.barOpacity; onMoved: v => Settings.set("barOpacity", v) }
                }
                SettingRow {
                    label: I18n.t("Vibrancy"); keywords: "bar vibrancy vibrant color tint accent saturation"
                    description: I18n.t("Tints the bar toward your wallpaper's accent color. 0% is the plain dark surface.")
                    ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.barVibrancy; onMoved: v => Settings.set("barVibrancy", v) }
                }
                SettingRow {
                    label: I18n.t("Border")
                    Toggle { checked: root.cfg.barBorder; onToggled: v => Settings.set("barBorder", v) }
                }
                SettingRow {
                    label: I18n.t("Drop shadow")
                    Toggle { checked: root.cfg.barShadow; onToggled: v => Settings.set("barShadow", v) }
                }
                SettingRow {
                    label: I18n.t("Color sheen")
                    description: I18n.t("Faint wallpaper-colored gradient and glass highlight")
                    Toggle { checked: root.cfg.barSheen; onToggled: v => Settings.set("barSheen", v) }
                }
                SettingRow { label: I18n.t("Module style") }
                Segmented {
                    current: root.cfg.chipStyle
                    onPicked: v => Settings.set("chipStyle", v)
                    options: [{ label: I18n.t("Filled"), value: "filled" }, { label: I18n.t("Outlined"), value: "outlined" }, { label: I18n.t("Flat"), value: "flat" }]
                }
                SettingRow { label: I18n.t("Module shape") }
                Segmented {
                    current: root.cfg.chipShape
                    onPicked: v => Settings.set("chipShape", v)
                    options: [{ label: I18n.t("Pill"), value: "pill" }, { label: I18n.t("Rounded"), value: "rounded" }, { label: I18n.t("Square"), value: "square" }]
                }
            }

            SettingSection {
                title: I18n.t("Bar surface")
                SettingRow {
                    label: I18n.t("Density"); keywords: "compact comfortable spacious padding spacing tight roomy size"
                    description: I18n.t("Padding inside modules and the gaps between them")
                }
                Segmented {
                    current: root.cfg.barDensity
                    onPicked: v => Settings.set("barDensity", v)
                    options: [{ label: I18n.t("Compact"), value: "compact" }, { label: I18n.t("Comfortable"), value: "comfortable" }, { label: I18n.t("Spacious"), value: "spacious" }]
                }
                SettingRow {
                    label: I18n.t("Background fill"); keywords: "gradient fade wash transparent ends bar background"
                    description: I18n.t("Solid · Gradient: accent wash toward the screen edge · Fade: opaque in the middle, see-through at the ends")
                }
                Segmented {
                    current: root.cfg.barFill
                    onPicked: v => Settings.set("barFill", v)
                    options: [{ label: I18n.t("Solid"), value: "solid" }, { label: I18n.t("Gradient"), value: "gradient" }, { label: I18n.t("Fade"), value: "fade" }]
                }
                SettingRow {
                    label: I18n.t("Accent edge"); keywords: "line glow animated border underline strip rgb flowing neon bar"
                    description: I18n.t("A colored line along the bar's inner edge. Animated flows between your two accent colors. Not shown for Islands.")
                }
                Segmented {
                    current: root.cfg.barEdge
                    onPicked: v => Settings.set("barEdge", v)
                    options: [{ label: I18n.t("None"), value: "none" }, { label: I18n.t("Line"), value: "line" }, { label: I18n.t("Glow"), value: "glow" }, { label: I18n.t("Animated"), value: "animated" }]
                }
                SettingRow {
                    visible: root.cfg.barEdge !== "none"
                    label: I18n.t("Edge thickness")
                    ValueSlider { from: 1; to: 5; stepSize: 1; suffix: " px"; value: root.cfg.barEdgeWidth; onMoved: v => Settings.set("barEdgeWidth", v) }
                }
                SettingRow {
                    label: I18n.t("Dock flares"); keywords: "inverse corner dock curve notch attached edge to edge"
                    description: I18n.t("Curved flares where an Attached bar meets the screen sides")
                    Toggle { checked: root.cfg.barFlares; onToggled: v => Settings.set("barFlares", v) }
                }
                SettingRow {
                    label: I18n.t("Module separators"); keywords: "divider dot line slash diamond between"
                    description: I18n.t("A small mark between modules in each zone")
                }
                Segmented {
                    current: root.cfg.barDivider
                    onPicked: v => Settings.set("barDivider", v)
                    options: [{ label: I18n.t("None"), value: "none" }, { label: I18n.t("● Dot"), value: "dot" }, { label: I18n.t("│ Line"), value: "line" },
                              { label: "/ Slash", value: "slash" }, { label: "◆ Diamond", value: "diamond" }]
                }
            }

            SettingSection {
                title: I18n.t("Module effects")
                SettingRow {
                    label: I18n.t("Effect"); keywords: "glass frosted gradient neon outline underline neumorphic soft bracket chip capsule module"
                    description: I18n.t("Glass: frosted · Gradient: accent fill · Neon: glowing outline · Underline · Soft: raised · Bracket: [ ]")
                }
                Segmented {
                    current: root.cfg.chipEffect
                    onPicked: v => Settings.set("chipEffect", v)
                    options: [{ label: I18n.t("None"), value: "none" }, { label: I18n.t("Glass"), value: "glass" }, { label: I18n.t("Gradient"), value: "gradient" }, { label: "Neon", value: "neon" },
                              { label: I18n.t("Underline"), value: "underline" }, { label: I18n.t("Soft"), value: "soft" }, { label: I18n.t("Bracket"), value: "bracket" }]
                }
                SettingRow {
                    label: I18n.t("Accent colors"); keywords: "rainbow gradient tertiary color mode borders glow per module"
                    description: I18n.t("Colors borders, effects and glow. Rainbow and Gradient spread across the bar from left to right.")
                }
                Segmented {
                    current: root.cfg.chipAccent
                    onPicked: v => Settings.set("chipAccent", v)
                    options: [{ label: I18n.t("Primary"), value: "none" }, { label: I18n.t("Tertiary"), value: "tertiary" }, { label: I18n.t("Gradient"), value: "gradient" }, { label: I18n.t("Rainbow"), value: "rainbow" }]
                }
                SettingRow {
                    label: I18n.t("Glow"); keywords: "halo shadow accent glow chip module"
                    description: I18n.t("A soft accent halo around every module")
                    ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.chipGlow; onMoved: v => Settings.set("chipGlow", v) }
                }
                SettingRow {
                    label: I18n.t("Hover animation"); keywords: "lift pulse bounce press hover chip module"
                }
                Segmented {
                    current: root.cfg.chipHover
                    onPicked: v => Settings.set("chipHover", v)
                    options: [{ label: I18n.t("Lift"), value: "lift" }, { label: I18n.t("Pulse"), value: "pulse" }, { label: I18n.t("Bounce"), value: "bounce" }, { label: I18n.t("None"), value: "none" }]
                }
                SettingRow {
                    label: I18n.t("Entrance animation"); keywords: "appear intro startup rise fade pop slide chip module"
                    description: I18n.t("How modules appear when the bar loads")
                }
                Segmented {
                    current: root.cfg.chipEntrance
                    onPicked: v => Settings.set("chipEntrance", v)
                    options: [{ label: I18n.t("Rise"), value: "rise" }, { label: "Pop", value: "pop" }, { label: I18n.t("Slide"), value: "slide" }, { label: I18n.t("None"), value: "none" }]
                }
                SettingRow {
                    label: I18n.t("Icon size"); keywords: "icons bigger smaller glyph status bar"
                    description: I18n.t("Adjusts all bar icons relative to the default")
                    ValueSlider { from: -3; to: 5; stepSize: 1; suffix: " px"; value: root.cfg.barIconSize; onMoved: v => Settings.set("barIconSize", v) }
                }
                SettingRow {
                    label: I18n.t("Icon colors"); keywords: "mono monochrome status icons tint"
                    description: I18n.t("Errors and muted states keep their warning colors")
                }
                Segmented {
                    current: root.cfg.barIconColor
                    onPicked: v => Settings.set("barIconColor", v)
                    options: [{ label: I18n.t("Accent"), value: "accent" }, { label: I18n.t("Tertiary"), value: "tertiary" }, { label: I18n.t("Monochrome"), value: "mono" }]
                }
            }

            SettingSection {
                title: I18n.t("Layout")
                BarLayoutEditor {
                    Layout.fillWidth: true
                    catalog: Settings.barModuleCatalog.concat((Settings.s.customModules ?? []).map(m => ({ id: m.id, icon: m.icon || "󰘳", short: m.name, name: m.name })))
                    layout: root.cfg.barLayout ?? ({})
                    onLayoutEdited: L => Settings.set("barLayout", L)
                    onModuleClicked: id => root.openModuleSettings(id)
                }
            }

            CustomModulesSection {}

            SettingSection {
                title: I18n.t("Workspaces")
                SettingRow {
                    label: I18n.t("Always show")
                    description: I18n.t("Workspaces beyond this appear while they have windows")
                    ValueSlider { from: 1; to: 10; stepSize: 1; value: root.cfg.wsCount; onMoved: v => Settings.set("wsCount", v) }
                }
                SettingRow {
                    label: I18n.t("Show empty workspaces")
                    Toggle { checked: root.cfg.wsShowEmpty; onToggled: v => Settings.set("wsShowEmpty", v) }
                }
                SettingRow {
                    label: I18n.t("Background opacity")
                    description: I18n.t("How see-through the workspaces capsule is")
                    keywords: "workspaces transparency transparent alpha opaque"
                    ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.wsOpacity; onMoved: v => Settings.set("wsOpacity", v) }
                }
                SettingRow {
                    label: I18n.t("Active pill opacity")
                    description: I18n.t("The highlight behind the current workspace")
                    keywords: "workspaces transparency transparent alpha opaque indicator"
                    ValueSlider { from: 0; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.wsActiveOpacity; onMoved: v => Settings.set("wsActiveOpacity", v) }
                }
                SettingRow { label: I18n.t("Style") }
                Segmented {
                    current: root.cfg.wsStyle
                    onPicked: v => Settings.set("wsStyle", v)
                    options: [{ label: "1 2 3", value: "numbers" }, { label: "● ○ ○", value: "dots" },
                              { label: "I II III", value: "roman" }, { label: "一 二 三", value: "kanji" }]
                }
                SettingRow {
                    label: I18n.t("Active indicator"); keywords: "workspace highlight pill underline outline glow block"
                    description: I18n.t("How the current workspace is marked")
                }
                Segmented {
                    current: root.cfg.wsIndicator
                    onPicked: v => Settings.set("wsIndicator", v)
                    options: [{ label: I18n.t("Pill"), value: "pill" }, { label: I18n.t("Block"), value: "block" }, { label: I18n.t("Outline"), value: "outline" },
                              { label: I18n.t("Underline"), value: "underline" }, { label: I18n.t("Glow"), value: "glow" }]
                }
                SettingRow { label: I18n.t("Indicator color"); keywords: "workspace accent tertiary secondary" }
                Segmented {
                    current: root.cfg.wsColor
                    onPicked: v => Settings.set("wsColor", v)
                    options: [{ label: I18n.t("Primary"), value: "primary" }, { label: I18n.t("Secondary"), value: "secondary" }, { label: I18n.t("Tertiary"), value: "tertiary" }]
                }
                SettingRow {
                    label: I18n.t("App icons"); keywords: "workspace icon application window program"
                    description: I18n.t("Show the first app's icon on workspaces that have windows")
                    Toggle { checked: root.cfg.wsIcons; onToggled: v => Settings.set("wsIcons", v) }
                }
            }

            SettingSection {
                title: I18n.t("Clock")
                SettingRow {
                    label: I18n.t("24-hour time")
                    Toggle { checked: root.cfg.clock24h; onToggled: v => Settings.set("clock24h", v) }
                }
                SettingRow {
                    label: I18n.t("Show seconds")
                    Toggle { checked: root.cfg.clockSeconds; onToggled: v => Settings.set("clockSeconds", v) }
                }
                SettingRow {
                    label: I18n.t("Clock icon")
                    Toggle { checked: root.cfg.clockIcon; onToggled: v => Settings.set("clockIcon", v) }
                }
                SettingRow {
                    label: I18n.t("Show date")
                    description: I18n.t("Hovering the clock always shows the full date")
                    Toggle { checked: root.cfg.showDate; onToggled: v => Settings.set("showDate", v) }
                }
                Segmented {
                    visible: root.cfg.showDate
                    current: root.cfg.dateFormat
                    onPicked: v => Settings.set("dateFormat", v)
                    options: [{ label: I18n.t("Mon 16 Nov"), value: "short" }, { label: I18n.t("Monday, 16 November"), value: "long" },
                              { label: "16/11/2026", value: "numeric" }, { label: "2026-11-16", value: "iso" }]
                }
                SettingRow { label: I18n.t("Layout"); keywords: "clock stacked two line vertical time date" ; description: I18n.t("Inline, or time over date") }
                Segmented {
                    current: root.cfg.clockLayout
                    onPicked: v => Settings.set("clockLayout", v)
                    options: [{ label: I18n.t("Inline"), value: "inline" }, { label: I18n.t("Stacked"), value: "stacked" }]
                }
                SettingRow { label: I18n.t("Time display"); keywords: "clock kanji japanese words fuzzy text digital"; description: I18n.t("Digital · Kanji (十三時四十分) · Words (quarter past two)") }
                Segmented {
                    current: root.cfg.clockDisplay
                    onPicked: v => Settings.set("clockDisplay", v)
                    options: [{ label: I18n.t("Digital"), value: "digital" }, { label: I18n.t("漢字 Kanji"), value: "kanji" }, { label: I18n.t("Words"), value: "fuzzy" }]
                }
            }

            SettingSection {
                title: I18n.t("Status area")
                SettingRow {
                    label: I18n.t("Notifications bell")
                    Toggle { checked: root.cfg.statusBell; onToggled: v => Settings.set("statusBell", v) }
                }
                SettingRow {
                    label: I18n.t("Network")
                    Toggle { checked: root.cfg.statusNetwork; onToggled: v => Settings.set("statusNetwork", v) }
                }
                SettingRow {
                    label: "Bluetooth"
                    Toggle { checked: root.cfg.statusBluetooth; onToggled: v => Settings.set("statusBluetooth", v) }
                }
                SettingRow {
                    label: I18n.t("Volume")
                    Toggle { checked: root.cfg.statusVolume; onToggled: v => Settings.set("statusVolume", v) }
                }
                SettingRow {
                    label: I18n.t("Battery")
                    Toggle { checked: root.cfg.statusBattery; onToggled: v => Settings.set("statusBattery", v) }
                }
                SettingRow {
                    label: I18n.t("Show percentages")
                    description: I18n.t("Off = icons only")
                    Toggle { checked: root.cfg.statusPercent; onToggled: v => Settings.set("statusPercent", v) }
                }
                SettingRow {
                    label: I18n.t("Color by state"); keywords: "status icons red warning muted offline do not disturb battery level"
                    description: I18n.t("Offline network and muted sound turn red, Do Not Disturb turns secondary, battery color follows its charge")
                    Toggle { checked: root.cfg.statusStateColors; onToggled: v => Settings.set("statusStateColors", v) }
                }
                SettingRow { label: I18n.t("Battery style"); keywords: "battery ring bar gauge meter icon" }
                Segmented {
                    current: root.cfg.batteryStyle
                    onPicked: v => Settings.set("batteryStyle", v)
                    options: [{ label: I18n.t("󰁹 Icon"), value: "icon" }, { label: I18n.t("◔ Ring"), value: "ring" }, { label: I18n.t("▭ Bar"), value: "bar" }]
                }
            }

            SettingSection {
                title: I18n.t("Other modules")
                SettingRow { label: I18n.t("CPU & RAM style") }
                Segmented {
                    current: root.cfg.statsStyle
                    onPicked: v => Settings.set("statsStyle", v)
                    options: [{ label: I18n.t("◔ Rings"), value: "rings" }, { label: I18n.t("󰍛 Icons"), value: "text" }, { label: I18n.t("▬ Bars"), value: "bars" }, { label: I18n.t("▂▄▆ Ticks"), value: "ticks" }]
                }
                SettingRow {
                    label: I18n.t("CPU & RAM labels"); keywords: "stats cpu ram text label name"
                    Toggle { checked: root.cfg.statsLabels; onToggled: v => Settings.set("statsLabels", v) }
                }
                SettingRow {
                    label: I18n.t("Heat colors"); keywords: "stats cpu ram load color gradient red"
                    description: I18n.t("Colors shift toward red as load climbs")
                    Toggle { checked: root.cfg.statsHeat; onToggled: v => Settings.set("statsHeat", v) }
                }
                SettingRow {
                    label: I18n.t("Warning level"); keywords: "stats cpu ram threshold red"
                    description: I18n.t("Load above this turns red")
                    ValueSlider { from: 0.5; to: 1; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.statsWarn; onMoved: v => Settings.set("statsWarn", v) }
                }
                SettingRow { label: I18n.t("Tray icon tint"); keywords: "system tray greyscale grayscale monochrome accent color icons"; description: I18n.t("Recolor tray icons to match the bar") }
                Segmented {
                    current: root.cfg.trayTint
                    onPicked: v => Settings.set("trayTint", v)
                    options: [{ label: I18n.t("None"), value: "none" }, { label: I18n.t("Grayscale"), value: "grey" }, { label: "Mono", value: "mono" }, { label: I18n.t("Accent"), value: "accent" }]
                }
                SettingRow {
                    label: I18n.t("Tray icon size"); keywords: "system tray"
                    ValueSlider { from: 14; to: 26; stepSize: 1; suffix: " px"; value: root.cfg.trayIconSize; onMoved: v => Settings.set("trayIconSize", v) }
                }
                SettingRow { label: I18n.t("Window title style"); keywords: "title bold italic caps uppercase" }
                Segmented {
                    current: root.cfg.titleStyle
                    onPicked: v => Settings.set("titleStyle", v)
                    options: [{ label: I18n.t("Normal"), value: "normal" }, { label: I18n.t("Bold"), value: "bold" }, { label: I18n.t("Italic"), value: "italic" }, { label: I18n.t("CAPS"), value: "caps" }]
                }
                SettingRow {
                    label: I18n.t("Window title: app icon"); keywords: "title icon"
                    Toggle { checked: root.cfg.titleIcon; onToggled: v => Settings.set("titleIcon", v) }
                }
                SettingRow {
                    label: I18n.t("Now playing: max title width")
                    ValueSlider { from: 80; to: 400; stepSize: 10; suffix: " px"; value: root.cfg.mediaMaxWidth; onMoved: v => Settings.set("mediaMaxWidth", v) }
                }
                SettingRow {
                    label: I18n.t("Now playing: bouncing bars")
                    Toggle { checked: root.cfg.mediaBars; onToggled: v => Settings.set("mediaBars", v) }
                }
                SettingRow {
                    label: I18n.t("Live lyrics: max width")
                    description: I18n.t("Longer lines scroll while they're sung")
                    keywords: "lrclib song karaoke"
                    ValueSlider { from: 120; to: 700; stepSize: 10; suffix: " px"; value: root.cfg.lyricsMaxWidth; onMoved: v => Settings.set("lyricsMaxWidth", v) }
                }
                SettingRow {
                    label: I18n.t("Live lyrics: timing")
                    description: I18n.t("Positive shows lines earlier, negative later")
                    keywords: "lrclib sync offset delay"
                    ValueSlider { from: -3000; to: 3000; stepSize: 100; suffix: " ms"; value: root.cfg.lyricsOffset; onMoved: v => Settings.set("lyricsOffset", v) }
                }
                SettingRow {
                    label: I18n.t("Window title: max width")
                    ValueSlider { from: 80; to: 500; stepSize: 10; suffix: " px"; value: root.cfg.titleMaxWidth; onMoved: v => Settings.set("titleMaxWidth", v) }
                }
            }
        }
    }

    Component {
        id: launcherPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Launcher")
                subtitle: I18n.t("Everything about the app launcher (SUPER+Space). Changes show the next time it opens.")
                keys: ["launcherWidth", "launcherHeight", "launcherPosition", "launcherDockFlares", "launcherDefaultView", "launcherIconSize", "launcherShowFrequent",
                       "launcherFrequentCount", "launcherShowCategories", "launcherShowFooter", "launcherShowCount", "launcherShowDesc",
                       "launcherShowActions", "launcherHints", "launcherOrbs", "launcherOrbStrength", "launcherPulse", "launcherStagger",
                       "launcherLaunchAnim", "launcherRankByUsage", "launcherMaxResults", "launcherCalc", "launcherRun", "launcherWeb",
                       "launcherWebEngine", "launcherTerminal", "launcherHidden"]
            }
            RowLayout {
                ActionButton {
                    primary: true
                    text: I18n.t("󰀻  Open launcher")
                    onClicked: { Globals.settingsOpen = false; Quickshell.execDetached(["qs", "ipc", "call", "launcher", "toggle"]); }
                }
            }
            SettingSection {
                title: I18n.t("Size & position")
                SettingRow {
                    label: I18n.t("Width")
                    ValueSlider { from: 480; to: 1200; stepSize: 20; suffix: " px"; value: root.cfg.launcherWidth; onMoved: v => Settings.set("launcherWidth", v) }
                }
                SettingRow {
                    label: I18n.t("Height")
                    ValueSlider { from: 360; to: 900; stepSize: 20; suffix: " px"; value: root.cfg.launcherHeight; onMoved: v => Settings.set("launcherHeight", v) }
                }
                SettingRow {
                    label: I18n.t("Position"); keywords: "dock docked bottom edge slide up pop out"
                    description: root.cfg.barPosition === "bottom" ? I18n.t("Docked to bottom isn't available while the bar is at the bottom") : ""
                }
                Segmented {
                    current: root.cfg.launcherPosition === "bottom" && root.cfg.barPosition === "bottom" ? "upper" : root.cfg.launcherPosition
                    onPicked: v => Settings.set("launcherPosition", v)
                    options: [{ label: I18n.t("Upper third"), value: "upper" }, { label: I18n.t("Centered"), value: "center" },
                              { label: I18n.t("Docked to bottom"), value: "bottom", disabled: root.cfg.barPosition === "bottom" }]
                }
                SettingRow {
                    visible: root.cfg.launcherPosition === "bottom" && root.cfg.barPosition !== "bottom"
                    label: I18n.t("Edge flares"); keywords: "dock corners curve concave"
                    description: I18n.t("Curved corners where the launcher meets the screen edge, so it looks like it grows out of it")
                    Toggle { checked: root.cfg.launcherDockFlares; onToggled: v => Settings.set("launcherDockFlares", v) }
                }
            }
            SettingSection {
                title: I18n.t("Browsing")
                SettingRow {
                    label: I18n.t("Show apps as")
                    description: I18n.t("What you see before typing anything")
                }
                Segmented {
                    current: root.cfg.launcherDefaultView
                    onPicked: v => Settings.set("launcherDefaultView", v)
                    options: [{ label: I18n.t("󰕰  Grid"), value: "grid" }, { label: I18n.t("󰉹  List"), value: "list" }]
                }
                SettingRow {
                    visible: root.cfg.launcherDefaultView === "grid"
                    label: I18n.t("Grid icon size")
                    ValueSlider { from: 32; to: 72; stepSize: 2; suffix: " px"; value: root.cfg.launcherIconSize; onMoved: v => Settings.set("launcherIconSize", v) }
                }
                SettingRow {
                    label: I18n.t("Category chips")
                    description: I18n.t("Develop, Internet, Media… (Tab cycles them)")
                    Toggle { checked: root.cfg.launcherShowCategories; onToggled: v => Settings.set("launcherShowCategories", v) }
                }
                SettingRow {
                    label: I18n.t("Frequent apps")
                    description: I18n.t("Your most-launched apps above the grid. Alt+number launches them.")
                    Toggle { checked: root.cfg.launcherShowFrequent; onToggled: v => Settings.set("launcherShowFrequent", v) }
                }
                SettingRow {
                    visible: root.cfg.launcherShowFrequent
                    label: I18n.t("How many")
                    ValueSlider { from: 3; to: 9; stepSize: 1; value: root.cfg.launcherFrequentCount; onMoved: v => Settings.set("launcherFrequentCount", v) }
                }
            }
            SettingSection {
                title: I18n.t("Search")
                SettingRow {
                    label: I18n.t("Rank by how often you use apps")
                    Toggle { checked: root.cfg.launcherRankByUsage; onToggled: v => Settings.set("launcherRankByUsage", v) }
                }
                SettingRow {
                    label: I18n.t("Max results")
                    ValueSlider { from: 5; to: 100; stepSize: 5; value: root.cfg.launcherMaxResults; onMoved: v => Settings.set("launcherMaxResults", v) }
                }
                SettingRow {
                    label: I18n.t("App descriptions")
                    Toggle { checked: root.cfg.launcherShowDesc; onToggled: v => Settings.set("launcherShowDesc", v) }
                }
                SettingRow {
                    label: I18n.t("App actions")
                    description: I18n.t("Buttons like New Private Window under the selected app")
                    Toggle { checked: root.cfg.launcherShowActions; onToggled: v => Settings.set("launcherShowActions", v) }
                }
                SettingRow {
                    label: I18n.t("Result count")
                    Toggle { checked: root.cfg.launcherShowCount; onToggled: v => Settings.set("launcherShowCount", v) }
                }
                RowLayout {
                    ActionButton {
                        text: I18n.t("󰑓  Forget usage history")
                        onClicked: Quickshell.execDetached(["qs", "ipc", "call", "launcher", "resetUsage"])
                    }
                }
            }
            SettingSection {
                title: I18n.t("Quick modes")
                SettingRow {
                    label: I18n.t("Calculator")
                    description: I18n.t("Type a sum like 12*7 or =2^10. Enter copies the answer.")
                    Toggle { checked: root.cfg.launcherCalc; onToggled: v => Settings.set("launcherCalc", v) }
                }
                SettingRow {
                    label: I18n.t("Run commands")
                    description: I18n.t("Start with >  to run something in a terminal")
                    Toggle { checked: root.cfg.launcherRun; onToggled: v => Settings.set("launcherRun", v) }
                }
                SettingRow {
                    visible: root.cfg.launcherRun
                    label: I18n.t("Terminal for commands")
                    description: I18n.t("The command is appended as  sh -c '…'")
                    SettingText { text: root.cfg.launcherTerminal; placeholder: "kitty --hold"; onSubmitted: t => Settings.set("launcherTerminal", t.trim() || "kitty --hold") }
                }
                SettingRow {
                    label: I18n.t("Web search")
                    description: I18n.t("Start with ?  or pick the last result of any search")
                    Toggle { checked: root.cfg.launcherWeb; onToggled: v => Settings.set("launcherWeb", v) }
                }
                Segmented {
                    visible: root.cfg.launcherWeb
                    current: root.cfg.launcherWebEngine
                    onPicked: v => Settings.set("launcherWebEngine", v)
                    options: [{ label: "DuckDuckGo", value: "duckduckgo" }, { label: "Google", value: "google" }, { label: "Brave", value: "brave" },
                              { label: "Startpage", value: "startpage" }, { label: "Bing", value: "bing" }, { label: "Kagi", value: "kagi" }]
                }
            }
            SettingSection {
                title: I18n.t("Look & motion")
                SettingRow {
                    label: I18n.t("Drifting background light")
                    description: I18n.t("Slowly moving wallpaper-colored glow behind the glass")
                    Toggle { checked: root.cfg.launcherOrbs; onToggled: v => Settings.set("launcherOrbs", v) }
                }
                SettingRow {
                    visible: root.cfg.launcherOrbs
                    label: I18n.t("Glow strength")
                    ValueSlider { from: 0.05; to: 0.8; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.launcherOrbStrength; onMoved: v => Settings.set("launcherOrbStrength", v) }
                }
                SettingRow {
                    label: I18n.t("Pulsing search border")
                    Toggle { checked: root.cfg.launcherPulse; onToggled: v => Settings.set("launcherPulse", v) }
                }
                SettingRow {
                    label: I18n.t("Cascading entrance")
                    description: I18n.t("Apps rise in one after another")
                    Toggle { checked: root.cfg.launcherStagger; onToggled: v => Settings.set("launcherStagger", v) }
                }
                SettingRow {
                    label: I18n.t("Launch animation")
                    description: I18n.t("The panel swells and fades as an app opens. Off = closes instantly.")
                    Toggle { checked: root.cfg.launcherLaunchAnim; onToggled: v => Settings.set("launcherLaunchAnim", v) }
                }
                SettingRow {
                    label: I18n.t("Rotating hints")
                    Toggle { checked: root.cfg.launcherHints; onToggled: v => Settings.set("launcherHints", v) }
                }
                SettingRow {
                    label: I18n.t("Key hints footer")
                    Toggle { checked: root.cfg.launcherShowFooter; onToggled: v => Settings.set("launcherShowFooter", v) }
                }
            }
            SettingSection {
                title: I18n.t("Hidden apps")
                SettingRow {
                    label: I18n.t("Hide these apps")
                    keywords: "remove exclude blacklist hidden"
                    description: I18n.t("Comma-separated names. Tip: right-click an app in the launcher to hide it.")
                    SettingText { text: root.cfg.launcherHidden; placeholder: "e.g. XTerm, UXTerm"; onSubmitted: t => Settings.set("launcherHidden", t.trim()) }
                }
                RowLayout {
                    visible: root.cfg.launcherHidden !== ""
                    ActionButton { text: I18n.t("󰈈  Show all hidden apps"); onClicked: Settings.set("launcherHidden", "") }
                }
            }
        }
    }

    Component {
        id: inputPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Input")
                subtitle: I18n.t("Keyboard, mouse and touchpad.")
                keys: ["kbLayout", "kbOptions", "followMouse", "sensitivity", "naturalScroll", "tapToClick", "disableWhileTyping", "scrollFactor", "middleAsRight", "infiniteDesktop", "infiniteFloat",
                       "repeatRate", "repeatDelay", "numlockOn", "accelProfile", "leftHanded", "mouseNaturalScroll", "clickfinger", "middleEmulation", "tapAndDrag"]
            }
            SettingSection {
                title: I18n.t("Keyboard")
                SettingRow {
                    label: I18n.t("Layout")
                    description: I18n.t("XKB layout code, e.g. us, gb, de. Several: us,de")
                    SettingText { text: root.cfg.kbLayout; placeholder: "cz"; onSubmitted: t => Settings.set("kbLayout", t.trim() || "cz") }
                }
                SettingRow {
                    label: I18n.t("Options")
                    description: I18n.t("e.g. caps:escape  or  grp:alt_shift_toggle (switch layouts)")
                    SettingText { text: root.cfg.kbOptions; placeholder: I18n.t("none"); onSubmitted: t => Settings.set("kbOptions", t.trim()) }
                }
                SettingRow {
                    label: I18n.t("Key repeat delay"); keywords: "keyboard typematic hold"
                    description: I18n.t("How long to hold a key before it repeats")
                    ValueSlider { from: 150; to: 1000; stepSize: 25; suffix: " ms"; value: root.cfg.repeatDelay; onMoved: v => Settings.set("repeatDelay", v) }
                }
                SettingRow {
                    label: I18n.t("Key repeat rate"); keywords: "keyboard speed typematic"
                    ValueSlider { from: 10; to: 80; stepSize: 1; suffix: "/s"; value: root.cfg.repeatRate; onMoved: v => Settings.set("repeatRate", v) }
                }
                SettingRow {
                    label: I18n.t("Num Lock on at login")
                    Toggle { checked: root.cfg.numlockOn; onToggled: v => Settings.set("numlockOn", v) }
                }
            }
            SettingSection {
                title: I18n.t("Mouse")
                SettingRow {
                    label: I18n.t("Focus")
                    description: I18n.t("How windows get focus as the pointer moves")
                }
                Segmented {
                    current: root.cfg.followMouse
                    onPicked: v => Settings.set("followMouse", v)
                    options: [{ label: I18n.t("Click to focus"), value: 0 }, { label: I18n.t("Follow mouse"), value: 1 }, { label: I18n.t("Follow loosely"), value: 2 }]
                }
                SettingRow {
                    label: I18n.t("Pointer speed"); keywords: "mouse sensitivity"
                    ValueSlider { from: -1; to: 1; stepSize: 0.05; decimals: 2; value: root.cfg.sensitivity; onMoved: v => Settings.set("sensitivity", v) }
                }
                SettingRow {
                    label: I18n.t("Acceleration")
                    description: I18n.t("Flat = the pointer moves exactly as far as the mouse (good for games)")
                }
                Segmented {
                    current: root.cfg.accelProfile === "flat" ? "flat" : "adaptive"
                    onPicked: v => Settings.set("accelProfile", v)
                    options: [{ label: I18n.t("Adaptive"), value: "adaptive" }, { label: I18n.t("Flat"), value: "flat" }]
                }
                SettingRow {
                    label: I18n.t("Left-handed")
                    description: I18n.t("Swap the left and right buttons")
                    Toggle { checked: root.cfg.leftHanded; onToggled: v => Settings.set("leftHanded", v) }
                }
                SettingRow {
                    label: I18n.t("Natural scrolling for mice")
                    Toggle { checked: root.cfg.mouseNaturalScroll; onToggled: v => Settings.set("mouseNaturalScroll", v) }
                }
            }
            SettingSection {
                title: I18n.t("Buttons")
                Component.onCompleted: ydoProbe.running = true
                SettingRow {
                    label: I18n.t("Middle click acts as right click")
                    keywords: "mouse button remap swap middle right context menu wheel"
                    description: root.ydoState === "ready" ? I18n.t("Pressing the wheel opens context menus. Holding it right-drags.")
                               : root.ydoState === "stopped" ? I18n.t("The click helper isn't running. Start it below.")
                               : root.ydoState === "setting-up" ? I18n.t("Setting up… enter your password in the prompt.")
                               : root.ydoState === "failed" ? I18n.t("Setup didn't finish (cancelled or failed). Try again.")
                               : I18n.t("Needs a one-time setup (installs ydotool, asks for your password).")
                    Toggle {
                        enabled: !root.cfg.infiniteDesktop && (root.ydoState === "ready" || root.cfg.middleAsRight)
                        opacity: enabled ? 1 : 0.4
                        checked: root.cfg.middleAsRight
                        onToggled: v => Settings.set("middleAsRight", v)
                    }
                }
                SettingRow {
                    label: I18n.t("Infinite desktop")
                    keywords: "zoom out canvas pan roam scroll drag middle mouse wheel free workspace dark shadow infinite"
                    description: I18n.t("Hold the middle button and move the mouse to roam the desktop; press Super+minus / Super+equals to zoom out and in. Windows float on an endless canvas. Replaces middle-click while on. Super+Home resets the view.")
                    Toggle { checked: root.cfg.infiniteDesktop; onToggled: v => Settings.set("infiniteDesktop", v) }
                }
                SettingRow {
                    visible: root.cfg.infiniteDesktop
                    label: I18n.t("Float new windows")
                    keywords: "infinite desktop floating tile"
                    description: I18n.t("Open every window floating so it can be panned. Tiled windows are floated on the first pan.")
                    Toggle { checked: root.cfg.infiniteFloat; onToggled: v => Settings.set("infiniteFloat", v) }
                }
                RowLayout {
                    visible: root.ydoState !== "ready" && root.ydoState !== "unknown"
                    spacing: 8
                    ActionButton {
                        visible: root.ydoState === "missing" || root.ydoState === "failed"
                        primary: true
                        text: I18n.t("󰏗  Set up")
                        onClicked: { root.ydoState = "setting-up"; ydoSetup.running = true; }
                    }
                    ActionButton {
                        visible: root.ydoState === "stopped"
                        primary: true
                        text: I18n.t("󰐊  Start helper")
                        onClicked: root.ydoStart()
                    }
                }
            }
            SettingSection {
                title: "Touchpad"
                SettingRow {
                    label: I18n.t("Natural scrolling")
                    description: I18n.t("Content follows your fingers")
                    Toggle { checked: root.cfg.naturalScroll; onToggled: v => Settings.set("naturalScroll", v) }
                }
                SettingRow {
                    label: I18n.t("Tap to click")
                    Toggle { checked: root.cfg.tapToClick; onToggled: v => Settings.set("tapToClick", v) }
                }
                SettingRow {
                    label: I18n.t("Disable while typing")
                    Toggle { checked: root.cfg.disableWhileTyping; onToggled: v => Settings.set("disableWhileTyping", v) }
                }
                SettingRow {
                    label: I18n.t("Scroll speed"); keywords: "touchpad scrolling sensitivity"
                    ValueSlider { from: 0.2; to: 3; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.scrollFactor; onMoved: v => Settings.set("scrollFactor", v) }
                }
                SettingRow {
                    label: I18n.t("Tap and drag")
                    description: I18n.t("Double-tap and hold to drag")
                    Toggle { checked: root.cfg.tapAndDrag; onToggled: v => Settings.set("tapAndDrag", v) }
                }
                SettingRow {
                    label: I18n.t("Click with fingers")
                    description: I18n.t("Pressing with 2 fingers = right click, 3 = middle (instead of using pad areas)")
                    Toggle { checked: root.cfg.clickfinger; onToggled: v => Settings.set("clickfinger", v) }
                }
                SettingRow {
                    label: I18n.t("Middle-click emulation")
                    description: I18n.t("Press left and right together for a middle click")
                    Toggle { checked: root.cfg.middleEmulation; onToggled: v => Settings.set("middleEmulation", v) }
                }
            }
        }
    }

    Component {
        id: cursorPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Cursor & Gestures")
                subtitle: I18n.t("Pointer behavior, screen zoom and touchpad swipes.")
                keys: ["cursorHideAfter", "cursorHideOnKey", "cursorNoWarps", "cursorWarpOnWs", "cursorZoom",
                       "swipeDistance", "swipeInvert", "swipeForever", "swipeCreateNew", "swipeCancelRatio"]
            }
            SettingSection {
                title: I18n.t("Cursor")
                SettingRow {
                    label: I18n.t("Hide when idle")
                    ValueSlider { from: 0; to: 30; stepSize: 1; suffix: " s"; zeroText: "Never"; value: root.cfg.cursorHideAfter; onMoved: v => Settings.set("cursorHideAfter", v) }
                }
                SettingRow {
                    label: I18n.t("Hide while typing")
                    Toggle { checked: root.cfg.cursorHideOnKey; onToggled: v => Settings.set("cursorHideOnKey", v) }
                }
                SettingRow {
                    label: I18n.t("Don't move the cursor on focus")
                    description: I18n.t("Stops the pointer jumping to windows focused with the keyboard")
                    Toggle { checked: root.cfg.cursorNoWarps; onToggled: v => Settings.set("cursorNoWarps", v) }
                }
                SettingRow {
                    visible: !root.cfg.cursorNoWarps
                    label: I18n.t("Jump to the window when switching workspace")
                    Toggle { checked: root.cfg.cursorWarpOnWs; onToggled: v => Settings.set("cursorWarpOnWs", v) }
                }
            }
            SettingSection {
                title: I18n.t("Zoom")
                SettingRow {
                    label: I18n.t("Screen magnifier"); keywords: "zoom magnify accessibility"
                    description: I18n.t("Zooms in around the pointer. Handy for presentations or accessibility.")
                    ValueSlider { from: 1; to: 4; stepSize: 0.1; decimals: 1; suffix: "×"; value: root.cfg.cursorZoom; onMoved: v => Settings.set("cursorZoom", v) }
                }
                RowLayout {
                    visible: root.cfg.cursorZoom > 1
                    ActionButton { text: I18n.t("󰍉  Reset zoom"); onClicked: Settings.set("cursorZoom", 1.0) }
                }
            }
            SettingSection {
                title: I18n.t("Workspace swipe (3 fingers)")
                SettingRow {
                    label: I18n.t("Swipe distance")
                    description: I18n.t("How far to swipe for a full workspace change")
                    ValueSlider { from: 100; to: 1000; stepSize: 25; suffix: " px"; value: root.cfg.swipeDistance; onMoved: v => Settings.set("swipeDistance", v) }
                }
                SettingRow {
                    label: I18n.t("Commit threshold")
                    description: I18n.t("How much of the swipe is needed before it switches")
                    ValueSlider { from: 0.1; to: 0.9; stepSize: 0.05; displayScale: 100; suffix: "%"; value: root.cfg.swipeCancelRatio; onMoved: v => Settings.set("swipeCancelRatio", v) }
                }
                SettingRow {
                    label: I18n.t("Inverted direction")
                    description: I18n.t("Content follows your fingers (like natural scrolling)")
                    Toggle { checked: root.cfg.swipeInvert; onToggled: v => Settings.set("swipeInvert", v) }
                }
                SettingRow {
                    label: I18n.t("Swipe through several")
                    description: I18n.t("Keep going past the next workspace in one swipe")
                    Toggle { checked: root.cfg.swipeForever; onToggled: v => Settings.set("swipeForever", v) }
                }
                SettingRow {
                    label: I18n.t("Create a new workspace at the end")
                    Toggle { checked: root.cfg.swipeCreateNew; onToggled: v => Settings.set("swipeCreateNew", v) }
                }
            }
        }
    }

    Component {
        id: displaysPage
        DisplaysPage {}
    }
    Component {
        id: rulesPage
        RulesPage {}
    }
    Component {
        id: automationPage
        AutomationPage {}
    }
    Component {
        id: deskPage
        DeskWidgetsPage {}
    }
    Component {
        id: behaviorPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Behavior")
                subtitle: I18n.t("Focus, workspaces, fullscreen, terminal swallowing and display.")
                keys: ["focusOnActivate", "middleClickPaste", "enableSwallow", "swallowRegex", "closeSpecialOnEmpty", "hideSpecialOnWsChange",
                       "wsBackAndForth", "allowWsCycles", "onFocusUnderFullscreen", "exitRetainsFullscreen", "mouseWakes", "keyWakes",
                       "vrr", "directScanout", "xwaylandZeroScaling", "watchdogRssMb", "nightLight", "nightTemp", "weatherEnabled", "weatherLat", "weatherLon", "weatherPlace", "weatherUnit"]
            }
            SettingSection {
                title: I18n.t("Focus")
                SettingRow {
                    label: I18n.t("Apps can steal focus"); keywords: "activate urgent focus stealing"
                    description: I18n.t("Focus windows that ask for attention, e.g. a link opening in the browser")
                    Toggle { checked: root.cfg.focusOnActivate; onToggled: v => Settings.set("focusOnActivate", v) }
                }
                SettingRow {
                    label: I18n.t("Middle-click paste")
                    description: I18n.t("Paste the last selected text with the middle mouse button")
                    Toggle { checked: root.cfg.middleClickPaste; onToggled: v => Settings.set("middleClickPaste", v) }
                }
            }
            SettingSection {
                title: I18n.t("Workspaces")
                SettingRow {
                    label: I18n.t("Back and forth"); keywords: "previous workspace toggle"
                    description: I18n.t("Pressing the current workspace's key goes back to the previous one")
                    Toggle { checked: root.cfg.wsBackAndForth; onToggled: v => Settings.set("wsBackAndForth", v) }
                }
                SettingRow {
                    label: I18n.t("Cycle through history")
                    description: I18n.t("Repeating 'previous workspace' keeps walking back instead of toggling two")
                    Toggle { checked: root.cfg.allowWsCycles; onToggled: v => Settings.set("allowWsCycles", v) }
                }
                SettingRow {
                    label: I18n.t("Close scratchpad when empty")
                    Toggle { checked: root.cfg.closeSpecialOnEmpty; onToggled: v => Settings.set("closeSpecialOnEmpty", v) }
                }
                SettingRow {
                    label: I18n.t("Hide scratchpad when switching workspace")
                    Toggle { checked: root.cfg.hideSpecialOnWsChange; onToggled: v => Settings.set("hideSpecialOnWsChange", v) }
                }
            }
            SettingSection {
                title: I18n.t("Weather (dashboard)")
                SettingRow {
                    label: I18n.t("Show weather"); keywords: "forecast temperature open-meteo dashboard"
                    description: I18n.t("Off by default. When on, your coordinates are sent to open-meteo.com (no account) about every 30 minutes.")
                    Toggle { checked: root.cfg.weatherEnabled; onToggled: v => Settings.set("weatherEnabled", v) }
                }
                SettingRow {
                    label: I18n.t("Place"); description: I18n.t("Just a label for the dashboard")
                    SettingText { text: root.cfg.weatherPlace; placeholder: I18n.t("Home"); onSubmitted: t => Settings.set("weatherPlace", t) }
                }
                SettingRow {
                    label: I18n.t("Latitude"); description: I18n.t("e.g. 51.5072 (north is positive)")
                    SettingText { text: String(root.cfg.weatherLat); placeholder: "51.5072"
                                  onSubmitted: t => { const v = parseFloat(t); if (!isNaN(v)) Settings.set("weatherLat", Math.max(-90, Math.min(90, v))); } }
                }
                SettingRow {
                    label: I18n.t("Longitude"); description: I18n.t("e.g. -0.1276 (east is positive)")
                    SettingText { text: String(root.cfg.weatherLon); placeholder: "-0.1276"
                                  onSubmitted: t => { const v = parseFloat(t); if (!isNaN(v)) Settings.set("weatherLon", Math.max(-180, Math.min(180, v))); } }
                }
                SettingRow {
                    label: I18n.t("Units")
                    Segmented { current: root.cfg.weatherUnit; onPicked: v => Settings.set("weatherUnit", v)
                                options: [{ label: "°C  km/h", value: "metric" }, { label: "°F  mph", value: "imperial" }] }
                }
            }
            SettingSection {
                title: I18n.t("Shell health")
                SettingRow {
                    label: I18n.t("Warn when the shell uses a lot of memory"); keywords: "memory ram leak watchdog restart slow frozen animation"
                    description: I18n.t("Shows a notification with a Restart shell button. Never restarts by itself. 0 = off")
                    ValueSlider { from: 0; to: 3000; stepSize: 100; suffix: " MB"; value: root.cfg.watchdogRssMb; onMoved: v => Settings.set("watchdogRssMb", v) }
                }
            }
            SettingSection {
                title: I18n.t("Fullscreen")
                SettingRow {
                    label: I18n.t("Opening a window over fullscreen")
                    description: I18n.t("What happens to the fullscreen window")
                }
                Segmented {
                    current: root.cfg.onFocusUnderFullscreen
                    onPicked: v => Settings.set("onFocusUnderFullscreen", v)
                    options: [{ label: I18n.t("Stay behind it"), value: 0 }, { label: I18n.t("Take over fullscreen"), value: 1 }, { label: I18n.t("Leave fullscreen"), value: 2 }]
                }
                SettingRow {
                    label: I18n.t("Keep fullscreen when a window closes")
                    description: I18n.t("The next window on the workspace goes fullscreen")
                    Toggle { checked: root.cfg.exitRetainsFullscreen; onToggled: v => Settings.set("exitRetainsFullscreen", v) }
                }
            }
            HotCornersSection {}
            SettingSection {
                title: I18n.t("Terminal swallowing")
                SettingRow {
                    label: I18n.t("Swallow the terminal"); keywords: "swallowing hide terminal mpv"
                    description: I18n.t("When you launch a GUI app (mpv, imv, zathura…) from a terminal, it takes the terminal's place until it closes")
                    Toggle { checked: root.cfg.enableSwallow; onToggled: v => Settings.set("enableSwallow", v) }
                }
                SettingRow {
                    visible: root.cfg.enableSwallow
                    label: I18n.t("Terminals (class regex)")
                    description: I18n.t("Which windows can be swallowed")
                    SettingText { text: root.cfg.swallowRegex; placeholder: "^(kitty)$"; onSubmitted: t => Settings.set("swallowRegex", t.trim() || "^(kitty)$") }
                }
            }
            SettingSection {
                title: I18n.t("Display")
                SettingRow {
                    label: I18n.t("Variable refresh rate")
                    description: I18n.t("Adaptive sync / FreeSync, if your monitor supports it")
                }
                Segmented {
                    current: root.cfg.vrr
                    onPicked: v => Settings.set("vrr", v)
                    options: [{ label: I18n.t("Off"), value: 0 }, { label: I18n.t("Always"), value: 1 }, { label: I18n.t("Fullscreen only"), value: 2 }]
                }
                SettingRow {
                    label: I18n.t("Direct scanout")
                    description: I18n.t("Lower latency for fullscreen games; can cause glitches on some GPUs")
                }
                Segmented {
                    current: root.cfg.directScanout
                    onPicked: v => Settings.set("directScanout", v)
                    options: [{ label: I18n.t("Off"), value: 0 }, { label: I18n.t("On"), value: 1 }, { label: I18n.t("Games only"), value: 2 }]
                }
                SettingRow {
                    label: I18n.t("Sharp XWayland apps")
                    description: I18n.t("Stops blurry upscaling of X11 apps on scaled monitors (they may render small)")
                    Toggle { checked: root.cfg.xwaylandZeroScaling; onToggled: v => Settings.set("xwaylandZeroScaling", v) }
                }
                SettingRow {
                    label: I18n.t("Mouse wakes the screen")
                    Toggle { checked: root.cfg.mouseWakes; onToggled: v => Settings.set("mouseWakes", v) }
                }
                SettingRow {
                    label: I18n.t("Keyboard wakes the screen")
                    Toggle { checked: root.cfg.keyWakes; onToggled: v => Settings.set("keyWakes", v) }
                }
            }
        }
    }

    Component {
        id: idlePage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Idle & Lock")
                subtitle: I18n.t("What happens when you step away. Each step counts from your last input.")
                keys: ["dimAfter", "lockAfter", "screenOffAfter", "suspendAfter", "suspendOnBatteryOnly", "lockBlur", "lockDim", "lockSeconds", "lockShowDate"]
            }
            SettingSection {
                title: I18n.t("Timers")
                SettingRow {
                    label: I18n.t("Dim screen after")
                    ValueSlider { from: 0; to: 30; stepSize: 1; suffix: " min"; zeroText: "Never"; value: root.cfg.dimAfter; onMoved: v => Settings.set("dimAfter", v) }
                }
                SettingRow {
                    label: I18n.t("Lock after")
                    ValueSlider { from: 0; to: 60; stepSize: 1; suffix: " min"; zeroText: "Never"; value: root.cfg.lockAfter; onMoved: v => Settings.set("lockAfter", v) }
                }
                SettingRow {
                    label: I18n.t("Turn screen off after")
                    ValueSlider { from: 0; to: 60; stepSize: 1; suffix: " min"; zeroText: "Never"; value: root.cfg.screenOffAfter; onMoved: v => Settings.set("screenOffAfter", v) }
                }
                SettingRow {
                    label: I18n.t("Suspend after")
                    ValueSlider { from: 0; to: 120; stepSize: 5; suffix: " min"; zeroText: "Never"; value: root.cfg.suspendAfter; onMoved: v => Settings.set("suspendAfter", v) }
                }
                SettingRow {
                    label: I18n.t("Only suspend on battery")
                    description: I18n.t("When plugged in, never auto-suspend")
                    Toggle { checked: root.cfg.suspendOnBatteryOnly; onToggled: v => Settings.set("suspendOnBatteryOnly", v) }
                }
            }
            SettingSection {
                title: I18n.t("Right now")
                SettingRow {
                    label: I18n.t("Keep awake"); keywords: "caffeine inhibit idle sleep"
                    description: I18n.t("Temporarily block dimming, locking and sleep (not saved)")
                    Toggle { checked: Globals.keepAwake; onToggled: v => Globals.keepAwake = v }
                }
            }
            SettingSection {
                title: I18n.t("Lock screen")
                SettingRow {
                    label: I18n.t("Blur the wallpaper")
                    Toggle { checked: root.cfg.lockBlur; onToggled: v => Settings.set("lockBlur", v) }
                }
                SettingRow {
                    label: I18n.t("Darken"); keywords: "dim lock brightness"
                    ValueSlider { from: 0; to: 0.7; stepSize: 0.02; displayScale: 100; suffix: "%"; value: root.cfg.lockDim; onMoved: v => Settings.set("lockDim", v) }
                }
                SettingRow {
                    label: I18n.t("Show seconds")
                    description: I18n.t("12/24-hour follows the bar clock setting")
                    Toggle { checked: root.cfg.lockSeconds; onToggled: v => Settings.set("lockSeconds", v) }
                }
                SettingRow {
                    label: I18n.t("Show date")
                    Toggle { checked: root.cfg.lockShowDate; onToggled: v => Settings.set("lockShowDate", v) }
                }
                RowLayout {
                    ActionButton {
                        text: I18n.t("󰌾  Preview (unlocks after 15 s)")
                        onClicked: { Globals.settingsOpen = false; Quickshell.execDetached(["qs", "ipc", "call", "lock", "testLock"]); }
                    }
                }
            }
        }
    }

    Component {
        id: keybindsPage
        ColumnLayout {
            spacing: 16
            RowLayout {
                Layout.fillWidth: true
                PageHeader {
                    title: I18n.t("Keybinds")
                    subtitle: I18n.t("Click a shortcut to change it: toggle the modifiers, then press the key. Esc cancels. Changes apply instantly.")
                }
                ActionButton {
                    visible: root.cfg.keybinds !== "{}"
                    text: I18n.t("󰑓  Reset all")
                    onClicked: Settings.resetBinds()
                }
            }
            Repeater {
                model: [...new Set(Settings.bindActions.map(a => a.group))]
                SettingSection {
                    id: bindSec
                    required property string modelData
                    title: modelData
                    Repeater {
                        model: Settings.bindActions.filter(a => a.group === bindSec.modelData)
                        SettingRow {
                            id: bindRow
                            required property var modelData
                            readonly property string combo: { root.cfg.keybinds; return Settings.bindFor(modelData.id); }
                            readonly property var clashes: Settings.bindConflicts(modelData.id, combo)
                            label: modelData.label
                            keywords: "keybind shortcut hotkey key " + modelData.def
                            description: clashes.length ? I18n.t("󰀦 Also bound to: ") + clashes.join(", ") : ""
                            KeyCombo {
                                combo: bindRow.combo
                                defaultCombo: bindRow.modelData.def
                                onPicked: c => Settings.setBind(bindRow.modelData.id, c)
                            }
                        }
                    }
                }
            }
            SettingSection {
                title: I18n.t("Fixed")
                SettingRow { label: I18n.t("Go to workspace 1–10"); description: "SUPER + 1 … 0  (edit in hyprland.lua)" }
                SettingRow { label: I18n.t("Move window to workspace 1–10"); description: "SUPER + SHIFT + 1 … 0" }
                SettingRow { label: I18n.t("Move / resize window"); description: "SUPER + left drag / right drag" }
                SettingRow { label: I18n.t("Cycle workspaces"); description: "SUPER + scroll" }
                SettingRow { label: I18n.t("Volume, brightness and media keys"); description: I18n.t("The keyboard's media keys") }
            }
        }
    }

    Component {
        id: notifPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Notifications & OSD")
                subtitle: I18n.t("Popups, Do Not Disturb, and the volume/brightness indicator.")
                keys: ["notifTimeout", "notifPosition", "notifMaxPopups", "notifWidth", "osdEnabled", "osdPosition", "osdTimeout"]
            }
            SettingSection {
                title: I18n.t("Popups")
                SettingRow {
                    label: I18n.t("Show popups for"); keywords: "timeout duration notification"
                    description: I18n.t("Apps can request their own duration; critical alerts always stay")
                    ValueSlider { from: 2; to: 20; stepSize: 1; suffix: " s"; value: root.cfg.notifTimeout; onMoved: v => Settings.set("notifTimeout", v) }
                }
                SettingRow {
                    label: I18n.t("Do Not Disturb"); keywords: "dnd mute silence"
                    description: I18n.t("Hide popups (they still go to history). Not saved.")
                    Toggle { checked: Notifs.dnd; onToggled: v => Notifs.dnd = v }
                }
                SettingRow { label: I18n.t("Position") }
                Segmented {
                    current: root.cfg.notifPosition
                    onPicked: v => Settings.set("notifPosition", v)
                    options: [{ label: I18n.t("Left"), value: "left" }, { label: I18n.t("Center"), value: "center" }, { label: I18n.t("Right"), value: "right" }]
                }
                SettingRow {
                    label: I18n.t("Max on screen")
                    description: I18n.t("Older popups are moved to history")
                    ValueSlider { from: 1; to: 10; stepSize: 1; value: root.cfg.notifMaxPopups; onMoved: v => Settings.set("notifMaxPopups", v) }
                }
                SettingRow {
                    label: I18n.t("Width")
                    ValueSlider { from: 280; to: 560; stepSize: 10; suffix: " px"; value: root.cfg.notifWidth; onMoved: v => Settings.set("notifWidth", v) }
                }
                RowLayout {
                    ActionButton {
                        text: I18n.t("󰂞  Send test notification")
                        onClicked: Quickshell.execDetached(["notify-send", "-a", I18n.t("Settings"), I18n.t("Test notification"), I18n.t("This is how notifications look right now.")])
                    }
                }
            }
            SettingSection {
                title: I18n.t("Volume & brightness indicator")
                SettingRow {
                    label: I18n.t("Show indicator"); keywords: "osd volume brightness popup"
                    Toggle { checked: root.cfg.osdEnabled; onToggled: v => Settings.set("osdEnabled", v) }
                }
                SettingRow {
                    visible: root.cfg.osdEnabled
                    label: I18n.t("Position")
                }
                Segmented {
                    visible: root.cfg.osdEnabled
                    current: root.cfg.osdPosition
                    onPicked: v => Settings.set("osdPosition", v)
                    options: [{ label: I18n.t("󰁅  Bottom"), value: "bottom" }, { label: I18n.t("󰁝  Top"), value: "top" }]
                }
                SettingRow {
                    visible: root.cfg.osdEnabled
                    label: I18n.t("Stays for")
                    ValueSlider { from: 0.5; to: 5; stepSize: 0.25; decimals: 2; suffix: " s"; value: root.cfg.osdTimeout; onMoved: v => Settings.set("osdTimeout", v) }
                }
            }
        }
    }

    Component {
        id: panelsPage
        PanelsPage { }
    }

    Component {
        id: recordingPage
        ColumnLayout {
            spacing: 16
            PageHeader {
                title: I18n.t("Screen Recording")
                subtitle: I18n.t("Record the screen, a window or a region with wf-recorder. Start and stop from the keybinds, the control center, or the red timer in the bar.")
                keys: ["recMode", "recFormat", "recFps", "recQuality", "recEncoder", "recAudio", "recDir", "recCountdown", "recNotify", "recCopyPath"]
            }
            RowLayout {
                spacing: 10
                ActionButton {
                    primary: !Recorder.active
                    text: Recorder.active ? I18n.t("󰓛  Stop recording (") + Recorder.clock + ")" : I18n.t("󰑊  Start recording")
                    onClicked: { Globals.settingsOpen = false; Recorder.toggle(""); }
                }
                ActionButton {
                    text: I18n.t("󰉋  Open recordings folder")
                    onClicked: Quickshell.execDetached(["sh", "-c", "d=\"" + root.cfg.recDir.replace(/^~/, "$HOME") + "\"; mkdir -p \"$d\"; xdg-open \"$d\""])
                }
            }
            SettingSection {
                title: I18n.t("What to record")
                SettingRow {
                    label: I18n.t("Default target"); keywords: "region area window screen monitor full"
                    description: I18n.t("Used by the toggle keybind, the control center tile and the Start button")
                }
                Segmented {
                    current: root.cfg.recMode
                    onPicked: v => Settings.set("recMode", v)
                    options: [{ label: I18n.t("󰆞  Region"), value: "region" }, { label: I18n.t("󰖯  Window"), value: "window" }, { label: I18n.t("󰍹  Whole screen"), value: "full" }]
                }
                SettingRow {
                    label: I18n.t("Countdown"); keywords: "delay timer wait"
                    description: "Seconds to wait after picking the target, so you can get ready"
                    ValueSlider { from: 0; to: 10; stepSize: 1; suffix: " s"; value: root.cfg.recCountdown; onMoved: v => Settings.set("recCountdown", v) }
                }
            }
            SettingSection {
                title: I18n.t("Quality")
                SettingRow { label: I18n.t("Format"); keywords: "container mp4 mkv webm file type" }
                Segmented {
                    current: root.cfg.recFormat
                    onPicked: v => Settings.set("recFormat", v)
                    options: [{ label: "MP4", value: "mp4" }, { label: "MKV", value: "mkv" }, { label: "WebM", value: "webm" }]
                }
                SettingRow { label: I18n.t("Frame rate"); keywords: "fps smooth" }
                Segmented {
                    current: root.cfg.recFps
                    onPicked: v => Settings.set("recFps", v)
                    options: [{ label: "24", value: 24 }, { label: "30", value: 30 }, { label: "60", value: 60 }]
                }
                SettingRow { label: I18n.t("Quality"); keywords: "bitrate crf size compression" ; description: I18n.t("Higher looks better and makes bigger files") }
                Segmented {
                    current: root.cfg.recQuality
                    onPicked: v => Settings.set("recQuality", v)
                    options: [{ label: I18n.t("Small file"), value: "low" }, { label: I18n.t("Balanced"), value: "medium" }, { label: I18n.t("High"), value: "high" }]
                }
                SettingRow {
                    visible: root.cfg.recFormat !== "webm"
                    label: I18n.t("Encoder"); keywords: "gpu vaapi hardware software cpu x264 h264 amd"
                    description: I18n.t("Hardware (VAAPI, your GPU) uses far less CPU; software (x264) is the safest")
                }
                Segmented {
                    visible: root.cfg.recFormat !== "webm"
                    current: root.cfg.recEncoder
                    onPicked: v => Settings.set("recEncoder", v)
                    options: [{ label: "Software (x264)", value: "software" }, { label: "Hardware (VAAPI)", value: "hardware" }]
                }
            }
            SettingSection {
                title: "Audio"
                SettingRow { label: I18n.t("Record sound from"); keywords: "microphone mic system desktop speakers sound" }
                Segmented {
                    current: root.cfg.recAudio
                    onPicked: v => Settings.set("recAudio", v)
                    options: [{ label: I18n.t("None"), value: "none" }, { label: I18n.t("󰓃  System audio"), value: "system" }, { label: I18n.t("󰍬  Microphone"), value: "mic" }]
                }
            }
            SettingSection {
                title: I18n.t("Saving")
                SettingRow {
                    label: I18n.t("Save to"); keywords: "folder directory path location"
                    SettingText { text: root.cfg.recDir; placeholder: "~/Videos/Recordings"; onSubmitted: t => Settings.set("recDir", t.trim() || "~/Videos/Recordings") }
                }
                SettingRow {
                    label: I18n.t("Notify when saved"); keywords: "notification toast"
                    description: I18n.t("Shows a thumbnail; click it to play")
                    Toggle { checked: root.cfg.recNotify; onToggled: v => Settings.set("recNotify", v) }
                }
                SettingRow {
                    label: I18n.t("Copy file path when done"); keywords: "clipboard"
                    Toggle { checked: root.cfg.recCopyPath; onToggled: v => Settings.set("recCopyPath", v) }
                }
            }
        }
    }

    // ---------- middle click helper (ydotool) ----------
    property string ydoState: "unknown"   // ready | missing | stopped | setting-up | failed
    Process {
        id: ydoProbe
        command: ["sh", "-c", "command -v ydotool >/dev/null || { echo missing; exit; }; [ -w /dev/uinput ] || { echo missing; exit; }; "
                  + "pgrep -x ydotoold >/dev/null && echo ready || echo stopped"]
        stdout: StdioCollector { onStreamFinished: root.ydoState = this.text.trim() || "missing" }
    }
    Process {
        id: ydoSetup
        command: ["sh", "-c", "pkexec \"$HOME/.config/quickshell/scripts/setup-ydotool.sh\" && "
                  + "{ systemctl --user enable --now ydotool.service 2>/dev/null || (setsid ydotoold >/dev/null 2>&1 &); sleep 1; }"]
        onExited: code => { if (code !== 0) root.ydoState = "failed"; else ydoProbe.running = true; }
    }
    function ydoStart() {
        Quickshell.execDetached(["sh", "-c", "systemctl --user enable --now ydotool.service 2>/dev/null || (setsid ydotoold >/dev/null 2>&1 &)"]);
        ydoRecheck.restart();
    }
    Timer { id: ydoRecheck; interval: 1200; onTriggered: ydoProbe.running = true }

    // ---------- search ----------
    // The index is harvested from the pages themselves (every SettingRow,
    // SettingSection and page title), so new settings are searchable automatically.
    property string query: ""
    readonly property string q: query.trim().toLowerCase()
    property var searchIndex: []
    property int sel: 0
    property var pendingTarget: null
    readonly property var results: q === "" || searchIndex.length === 0 ? [] : search(q)
    onQChanged: { if (q !== "" && searchIndex.length === 0) buildIndex(); sel = 0; }

    Connections {
        target: I18n
        function onLanguageChanged() {
            root.searchIndex = [];
            root.sel = 0;
            if (root.q !== "") Qt.callLater(root.buildIndex);
        }
    }

    // what people type -> words the settings actually use
    readonly property var synonyms: ({
        "transparent": ["opacity", "glass"], "transparency": ["opacity", "glass"], "translucent": ["opacity"],
        "see": ["opacity"], "alpha": ["opacity"], "opaque": ["opacity"],
        "frosted": ["blur"], "glass": ["blur", "opacity"], "acrylic": ["blur"], "mica": ["blur"],
        "dark": ["dim", "darken", "brightness"], "darker": ["dim", "darken"], "bright": ["brightness"],
        "corner": ["rounding", "radius", "curve"], "corners": ["rounding", "radius"], "round": ["rounding", "radius"], "squircle": ["curve"],
        "gap": ["gaps", "spacing", "margin"], "padding": ["gaps", "margin"], "spacing": ["gaps"], "margin": ["gaps", "margin"],
        "speed": ["length", "rate", "speed", "time"], "fast": ["length", "speed", "rate"], "slow": ["length", "time"], "duration": ["length", "time", "for"],
        "mouse": ["pointer", "cursor", "mouse"], "pointer": ["cursor", "pointer"], "trackpad": ["touchpad"], "touch": ["touchpad"],
        "swipe": ["gesture", "swipe"], "gesture": ["swipe"], "gestures": ["swipe"], "finger": ["fingers", "swipe"],
        "sleep": ["suspend", "idle"], "hibernate": ["suspend"], "screensaver": ["idle", "lock", "dim"], "away": ["idle"],
        "password": ["lock"], "lockscreen": ["lock"], "wallpaper": ["wallpaper", "background"], "background": ["wallpaper"],
        "theme": ["color", "palette", "scheme"], "colour": ["color"], "colours": ["color"], "colors": ["color"], "accent": ["color", "palette"],
        "material": ["color", "scheme"], "matugen": ["color", "scheme"],
        "taskbar": ["bar"], "panel": ["bar", "popup"], "waybar": ["bar"], "statusbar": ["bar"], "dock": ["bar"],
        "time": ["clock"], "date": ["date", "clock"], "seconds": ["seconds", "clock"], "ampm": ["24-hour"], "12h": ["24-hour"], "24h": ["24-hour"],
        "keyboard": ["key", "keyboard", "layout"], "keys": ["key"], "caps": ["options"], "capslock": ["options"], "xkb": ["layout", "options"],
        "language": ["layout"], "numlock": ["num lock"], "typing": ["typing", "key"],
        "freesync": ["variable refresh"], "gsync": ["variable refresh"], "vrr": ["variable refresh"], "adaptive": ["variable refresh", "adaptive"],
        "hz": ["refresh"], "refresh": ["refresh"], "latency": ["scanout"], "tearing": ["scanout"], "gaming": ["scanout", "flat", "fullscreen"], "game": ["scanout", "flat", "fullscreen"],
        "dnd": ["do not disturb"], "disturb": ["do not disturb"], "silent": ["do not disturb"], "quiet": ["do not disturb"],
        "toast": ["popup", "notification"], "toasts": ["popup"], "alerts": ["notification"],
        "volume": ["indicator", "volume"], "osd": ["indicator"], "brightness": ["indicator", "brightness"],
        "magnifier": ["zoom", "magnifier"], "magnify": ["zoom"], "accessibility": ["zoom", "magnifier", "font"],
        "animation": ["animation", "motion"], "animations": ["animation"], "effects": ["animation", "blur", "shadow"], "motion": ["animation"], "bounce": ["pop"],
        "outline": ["border"], "frame": ["border"], "tiling": ["layout", "dwindle", "master", "scrolling"], "tile": ["layout"],
        "scratchpad": ["scratchpad", "special"], "special": ["scratchpad"], "fullscreen": ["fullscreen"], "maximize": ["fullscreen"],
        "battery": ["battery"], "power": ["suspend", "battery", "power"], "laptop": ["battery", "touchpad", "suspend"],
        "terminal": ["terminal", "kitty"], "kitty": ["terminal"], "swallow": ["swallow"],
        "font": ["font"], "text": ["font", "size"], "size": ["size", "width", "height"], "big": ["size", "zoom"], "small": ["size"],
        "focus": ["focus"], "click": ["click", "tap"], "rightclick": ["fingers"], "middle": ["middle"], "paste": ["paste"],
        "sensitivity": ["speed", "pointer"], "acceleration": ["acceleration"], "accel": ["acceleration"],
        "scroll": ["scroll", "scrolling"], "invert": ["natural", "inverted"], "reverse": ["natural", "inverted"],
        "workspace": ["workspace"], "desktop": ["workspace", "wallpaper"], "desktops": ["workspace"],
        "parallax": ["parallax"], "video": ["animated", "wallpaper"], "gif": ["animated"], "live": ["animated"],
        "tray": ["tray"], "music": ["playing", "media"], "media": ["playing"], "spotify": ["playing"], "player": ["playing"],
        "cpu": ["cpu"], "ram": ["cpu"], "memory": ["cpu"], "network": ["network"], "wifi": ["network"], "bluetooth": ["bluetooth"],
        "snap": ["snap"], "float": ["floating"], "floating": ["floating"], "drag": ["drag", "dragging"], "resize": ["resize", "resizes"],
        "x11": ["xwayland"], "blurry": ["xwayland"], "scale": ["xwayland", "scaling"], "hidpi": ["xwayland"],
        "reset": ["reset"], "default": ["reset"],
        "preset": ["themes", "theme"], "presets": ["themes", "theme"], "look": ["themes", "theme"], "style": ["themes"],
        "rice": ["themes"], "profile": ["themes"], "profiles": ["themes"]
    })

    function buildIndex() {
        const out = [];
        root.pages.forEach((p, pi) => {
            const obj = p.component.createObject(harvestHost);
            if (!obj) return;
            let subtitle = "";
            const walk = (o, section) => {
                for (const c of o.children ?? []) {
                    if (c.isSettingSection) {
                        if (c.title) out.push({ kind: "section", page: pi, label: c.title, section: c.title, description: "", keywords: "" });
                        walk(c, c.title);
                    } else if (c.isSettingRow) {
                        if (c.label) out.push({ kind: "row", page: pi, label: c.label, section: section, description: c.description ?? "", keywords: c.keywords ?? "" });
                    } else {
                        if (c.subtitle !== undefined && c.title !== undefined && c.keys !== undefined) subtitle = c.subtitle;
                        walk(c, section);
                    }
                }
            };
            walk(obj, "");
            out.push({ kind: "page", page: pi, label: p.name, section: "", description: subtitle, keywords: "" });
            obj.destroy();
        });
        searchIndex = out;
    }

    function norm(s) { return I18n.searchText(s).replace(/[^a-z0-9%×+ -]/g, " "); }
    function words(s) { return norm(s).split(/[\s-]+/).filter(w => w); }

    // edit distance <= 1 (substitution, insertion, deletion, transposition)
    function near(a, b) {
        if (Math.abs(a.length - b.length) > 1) return false;
        let i = 0;
        while (i < a.length && i < b.length && a[i] === b[i]) i++;
        if (i >= Math.min(a.length, b.length)) return true;
        return a.slice(i + 1) === b.slice(i + 1) || a.slice(i) === b.slice(i + 1) || a.slice(i + 1) === b.slice(i)
            || (a[i] === b[i + 1] && a[i + 1] === b[i] && a.slice(i + 2) === b.slice(i + 2));
    }
    // letters in order and close together ("dimstr" -> "dim strength")
    function subseq(t, s) {
        for (let start = s.indexOf(t[0]); start >= 0; start = s.indexOf(t[0], start + 1)) {
            let i = 1, j = start + 1;
            for (; j < s.length && i < t.length && j - start < t.length * 2; j++) if (s[j] === t[i]) i++;
            if (i === t.length) return true;
        }
        return false;
    }

    // how well one term matches one field
    function fieldScore(term, text, ws, w) {
        if (!text) return 0;
        if (ws.some(x => x === term)) return 10 * w;
        if (ws.some(x => x.startsWith(term))) return 8 * w;
        if (text.includes(term)) return 6 * w;
        if (term.length >= 4 && ws.some(x => x.length >= 4 && near(term, x))) return 4 * w;
        return 0;
    }

    function search(query) {
        const tokens = words(query);
        if (tokens.length === 0) return [];
        const phrase = norm(query).trim();
        const res = [];
        for (const e of searchIndex) {
            const f = {
                label: norm(e.label), section: norm(e.section), page: norm(root.pages[e.page].name),
                desc: norm(e.description), kw: norm(e.keywords)
            };
            const fw = { label: words(e.label), section: words(e.section), page: words(root.pages[e.page].name), desc: words(e.description), kw: words(e.keywords) };
            let total = 0, ok = true;
            for (const t of tokens) {
                const terms = [[t, 1]];
                for (const s of synonyms[t] ?? []) terms.push([s, 0.75]);
                if (t.length >= 3) for (const k in synonyms) if (k !== t && k.startsWith(t)) for (const s of synonyms[k]) terms.push([s, 0.6]);
                let best = 0;
                for (const [term, w] of terms) {
                    best = Math.max(best,
                        fieldScore(term, f.label, fw.label, 1.6 * w),
                        fieldScore(term, f.kw, fw.kw, 1.2 * w),
                        fieldScore(term, f.section, fw.section, 0.9 * w),
                        fieldScore(term, f.page, fw.page, 0.8 * w),
                        fieldScore(term, f.desc, fw.desc, 0.7 * w));
                }
                if (best === 0 && t.length >= 3 && subseq(t, f.label.replace(/ /g, ""))) best = 3;
                if (best === 0) { ok = false; break; }
                total += best;
            }
            if (!ok) continue;
            if (f.label === phrase) total += 30;
            else if (f.label.startsWith(phrase)) total += 18;
            else if (f.label.includes(phrase)) total += 10;
            if (e.kind === "section") total *= 0.85;
            if (e.kind === "page") total *= 0.9;
            res.push(Object.assign({ score: total }, e));
        }
        res.sort((a, b) => b.score - a.score || a.page - b.page);
        return res.slice(0, 50);
    }

    // label with the typed words highlighted
    function highlight(label) {
        const esc = s => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        const lower = label.toLowerCase();
        const mark = new Array(label.length).fill(false);
        for (const t of words(query)) {
            let i = lower.indexOf(t);
            while (i >= 0) { for (let k = i; k < i + t.length; k++) mark[k] = true; i = lower.indexOf(t, i + t.length); }
        }
        let out = "", on = false;
        for (let i = 0; i < label.length; i++) {
            if (mark[i] !== on) { out += mark[i] ? `<font color="${Theme.primary}"><b>` : "</b></font>"; on = mark[i]; }
            out += esc(label[i]);
        }
        return out + (on ? "</b></font>" : "");
    }

    function openResult(r) {
        if (!r) return;
        query = "";
        keys.forceActiveFocus();
        pendingTarget = r;
        if (page === r.page) locateTimer.restart();
        else page = r.page;
    }

    // find the row/section on the loaded page, scroll to it and flash it
    function locate() {
        const r = pendingTarget;
        pendingTarget = null;
        if (!r || !pageLoader.item || r.kind === "page") return;
        let found = null, foundSection = null;
        const walk = (o, sec) => {
            for (const c of o.children ?? []) {
                if (found) return;
                if (c.isSettingSection) {
                    if (r.kind === "section" && c.title === r.label) { found = c; return; }
                    if (c.title === r.section) foundSection = c;
                    walk(c, c);
                } else if (c.isSettingRow && r.kind === "row" && c.label === r.label && (sec?.title ?? "") === r.section) {
                    found = c.visible && sec?.visible !== false ? c : (sec?.visible !== false ? sec : null);
                    return;
                } else walk(c, sec);
            }
        };
        walk(pageLoader.item, null);
        const target = found ?? foundSection;
        if (!target || !target.visible) return;
        const p = target.mapToItem(pageLoader, 0, 0);
        flash.x = p.x - 8; flash.y = p.y - 6;
        flash.width = target.width + 16; flash.height = target.height + 12;
        scrollAnim.to = Math.max(0, Math.min(flick.contentHeight - flick.height, p.y - flick.height * 0.3));
        scrollAnim.restart();
        flashAnim.restart();
    }

    Timer { id: locateTimer; interval: 60; onTriggered: root.locate() }
    Connections {
        target: Globals
        function onSettingsOpenChanged() { if (!Globals.settingsOpen) root.query = ""; }
    }

    // ---------- window ----------
    Overlay {
        name: "settings"
        open: Globals.settingsOpen
        onCloseRequested: Globals.settingsOpen = false

        GlassPanel {
            id: panel
            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 1000)
            height: Math.min(parent.height - 90, 700)

            Item {
                id: keys
                focus: true
                Keys.onPressed: e => {
                    const plain = !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier));
                    if ((e.key === Qt.Key_F && (e.modifiers & Qt.ControlModifier)) || e.key === Qt.Key_Slash) {
                        searchInput.forceActiveFocus(); e.accepted = true; return;
                    }
                    if (plain && e.text.length === 1 && e.text > " " ) {
                        root.query += e.text; searchInput.forceActiveFocus(); searchInput.cursorPosition = root.query.length;
                        e.accepted = true; return;
                    }
                    if (e.key === Qt.Key_Down || (e.key === Qt.Key_Tab && !(e.modifiers & Qt.ShiftModifier)))
                        root.page = (root.page + 1) % root.pages.length;
                    else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab)
                        root.page = (root.page + root.pages.length - 1) % root.pages.length;
                    else return;
                    e.accepted = true;
                }
            }

            // pages are instantiated here briefly to build the search index
            Item { id: harvestHost; visible: false; width: 600; height: 10 }

            RowLayout {
                anchors.fill: parent
                spacing: 0

                // Sidebar
                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: Math.min(Settings.s.uiSidebarWidth, panel.width * 0.45)
                    clip: true
                    color: Theme.alpha(Theme.surfaceContainer, 0.45)
                    radius: panel.radius
                    // square off the right edge
                    Rectangle {
                        anchors.right: parent.right
                        width: parent.radius; height: parent.height
                        color: parent.color
                    }

                    // "more pages below" hint over the nav list
                    Rectangle {
                        id: navMore
                        readonly property bool needed: root.q === "" && navFlick.contentHeight > navFlick.height
                                                       && navFlick.contentY + navFlick.height < navFlick.contentHeight - 4
                        width: 26; height: 26; radius: 13
                        x: navFlick.parent.x + navFlick.x + navFlick.width - width - 4
                        y: navFlick.parent.y + navFlick.y + navFlick.height - height - 2
                        z: 5
                        opacity: needed ? 1 : 0
                        visible: opacity > 0
                        color: Theme.alpha(Theme.primaryContainer, 0.92)
                        border.width: 1
                        border.color: Theme.alpha(Theme.primary, 0.45)
                        Behavior on opacity { NumberAnimation { duration: 180 } }
                        Text {
                            id: chev
                            anchors.centerIn: parent
                            text: "󰅀"
                            color: Theme.textOnPrimaryContainer
                            font.family: Theme.font
                            font.pixelSize: 15
                            SequentialAnimation on anchors.verticalCenterOffset {
                                loops: Animation.Infinite; running: navMore.needed
                                NumberAnimation { to: 2; duration: 700; easing.type: Easing.InOutSine }
                                NumberAnimation { to: -1; duration: 700; easing.type: Easing.InOutSine }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: navFlick.contentY = Math.min(navFlick.contentHeight - navFlick.height, navFlick.contentY + 180)
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.bottomMargin: 12
                            Layout.leftMargin: 6
                            spacing: 10
                            Rectangle {
                                implicitWidth: 34; implicitHeight: 34; radius: 10
                                color: Theme.primary
                                Text {
                                    anchors.centerIn: parent
                                    text: "󰒓"
                                    color: Theme.textOnPrimary
                                    font.family: Theme.font
                                    font.pixelSize: 18
                                }
                            }
                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                elide: Text.ElideRight
                                text: I18n.t("Settings")
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize + 4
                                font.weight: Font.Bold
                            }
                        }

                        // search field
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.bottomMargin: 10
                            implicitHeight: 36
                            radius: 18
                            color: Theme.alpha(Theme.surfaceContainerHigh, searchInput.activeFocus ? 0.95 : 0.6)
                            border.width: searchInput.activeFocus ? 2 : 1
                            border.color: searchInput.activeFocus ? Theme.primary : Theme.alpha(Theme.outline, 0.25)
                            Behavior on color { ColorAnimation { duration: 150 } }

                            Text {
                                id: searchIcon
                                anchors.left: parent.left
                                anchors.leftMargin: 13
                                anchors.verticalCenter: parent.verticalCenter
                                text: "󰍉"
                                color: searchInput.activeFocus ? Theme.primary : Theme.subtext
                                font.family: Theme.font
                                font.pixelSize: 15
                            }
                            TextInput {
                                id: searchInput
                                anchors.left: searchIcon.right
                                anchors.right: clearBtn.left
                                anchors.leftMargin: 9
                                anchors.rightMargin: 4
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.query
                                onTextEdited: root.query = text
                                color: Theme.text
                                selectionColor: Theme.primary
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize - 1
                                clip: true
                                Keys.onPressed: e => {
                                    if (e.key === Qt.Key_Down) root.sel = Math.min(root.results.length - 1, root.sel + 1);
                                    else if (e.key === Qt.Key_Up) root.sel = Math.max(0, root.sel - 1);
                                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.openResult(root.results[root.sel]);
                                    else if (e.key === Qt.Key_Escape) {
                                        if (root.query !== "") root.query = "";
                                        else keys.forceActiveFocus();
                                    } else return;
                                    e.accepted = true;
                                }
                                Text {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: !searchInput.text
                                    text: searchInput.activeFocus ? I18n.t("Type to search…") : I18n.t("Search  (just type)")
                                    color: Theme.outline
                                    font: searchInput.font
                                }
                            }
                            Text {
                                id: clearBtn
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                visible: root.query !== ""
                                text: "󰅖"
                                color: Theme.subtext
                                font.family: Theme.font
                                font.pixelSize: 13
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: { root.query = ""; keys.forceActiveFocus(); }
                                }
                            }
                        }

                        Flickable {
                            id: navFlick
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            Layout.minimumHeight: 120
                            contentWidth: width
                            contentHeight: navCol.implicitHeight
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            flickableDirection: Flickable.VerticalFlick
                            // keep the selected page in view when it changes (search, keyboard, IPC)
                            Connections {
                                target: root
                                function onPageChanged() {
                                    const top = root.page * 36, bottom = top + 34;
                                    if (top < navFlick.contentY) navFlick.contentY = top;
                                    else if (bottom > navFlick.contentY + navFlick.height) navFlick.contentY = bottom - navFlick.height;
                                }
                            }

                            // sliding selection highlight
                            Rectangle {
                                width: navFlick.width
                                height: 34
                                radius: 12
                                y: root.page * (34 + navCol.spacing)
                                readonly property string look: Settings.s.uiSidebarStyle   // pill | soft | outline | rail
                                color: look === "pill" ? Theme.alpha(Theme.primary, root.q !== "" ? 0.35 : 0.9)
                                     : look === "outline" ? "transparent" : Theme.alpha(Theme.primary, root.q !== "" ? 0.08 : 0.18)
                                border.width: look === "outline" ? 2 : 0
                                border.color: Theme.alpha(Theme.primary, root.q !== "" ? 0.4 : 1)
                                Rectangle {
                                    visible: parent.look === "rail"
                                    x: 0; y: 7; width: 3; height: parent.height - 14; radius: 2
                                    color: Theme.primary
                                }
                                Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
                            }

                            Column {
                                id: navCol
                                width: navFlick.width
                                spacing: 2
                                Repeater {
                                    model: root.pages
                                    Item {
                                        id: nav
                                        required property var modelData
                                        required property int index
                                        readonly property bool current: root.page === index
                                        width: navCol.width
                                        height: 34

                                        Rectangle {
                                            anchors.fill: parent
                                            radius: 12
                                            color: Theme.primary
                                            opacity: navMouse.containsMouse && !nav.current ? 0.12 : 0
                                            Behavior on opacity { NumberAnimation { duration: 120 } }
                                        }
                                        RowLayout {
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.leftMargin: 12
                                            anchors.rightMargin: 12
                                            spacing: 12
                                            Item {   // fixed slot so every label starts at the same x
                                                Layout.preferredWidth: 20
                                                Layout.preferredHeight: 20
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: nav.modelData.icon
                                                    color: nav.current && Settings.s.uiSidebarStyle === "pill" ? Theme.textOnPrimary : Theme.primary
                                                    font.family: Theme.font
                                                    font.pixelSize: 16
                                                    Behavior on color { ColorAnimation { duration: 200 } }
                                                }
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                elide: Text.ElideRight
                                                text: nav.modelData.name
                                                color: nav.current ? (Settings.s.uiSidebarStyle === "pill" ? Theme.textOnPrimary : Theme.primary) : Theme.text
                                                font.family: Theme.font
                                                font.pixelSize: Theme.fontSize - 1
                                                font.weight: nav.current ? Font.Bold : Font.Normal
                                                Behavior on color { ColorAnimation { duration: 200 } }
                                            }
                                        }
                                        MouseArea {
                                            id: navMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: { root.query = ""; root.page = nav.index; }
                                        }
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.leftMargin: 8
                            spacing: 8
                            Text {
                                text: "󰄬"
                                color: Theme.primary
                                opacity: 0.8
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize - 2
                            }
                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                wrapMode: Text.Wrap
                                text: I18n.t("Changes are saved automatically")
                                color: Theme.outline
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize - 3
                                lineHeight: 1.1
                            }
                        }
                    }
                }

                // Content
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    Flickable {
                        id: flick
                        visible: root.q === ""
                        anchors.fill: parent
                        anchors.margins: 26
                        anchors.rightMargin: 20
                        contentHeight: pageLoader.implicitHeight + 10
                        boundsBehavior: Flickable.StopAtBounds
                        clip: true

                        Loader {
                            id: pageLoader
                            width: flick.width - 10
                            sourceComponent: root.pages[root.page].component
                            transform: Translate { id: pageShift }
                            onLoaded: { flick.contentY = 0; pageIn.restart(); if (root.pendingTarget) locateTimer.restart(); }

                            // highlight that pulses around a setting opened from search
                            Rectangle {
                                id: flash
                                z: 10
                                radius: 12
                                opacity: 0
                                color: Theme.alpha(Theme.primary, 0.12)
                                border.width: 2
                                border.color: Theme.primary
                                SequentialAnimation {
                                    id: flashAnim
                                    NumberAnimation { target: flash; property: "opacity"; from: 0; to: 1; duration: 180 }
                                    NumberAnimation { target: flash; property: "opacity"; to: 0.45; duration: 380 }
                                    NumberAnimation { target: flash; property: "opacity"; to: 1; duration: 380 }
                                    PauseAnimation { duration: 600 }
                                    NumberAnimation { target: flash; property: "opacity"; to: 0; duration: 700; easing.type: Easing.InCubic }
                                }
                            }
                            ParallelAnimation {
                                id: pageIn
                                NumberAnimation { target: pageLoader; property: "opacity"; from: Settings.s.uiPageTransition === "none" ? 1 : 0; to: 1; duration: 260 * Theme.anim; easing.type: Easing.OutCubic }
                                NumberAnimation { target: pageShift; property: "y"; from: Settings.s.uiPageTransition === "slide" ? 14 : Settings.s.uiPageTransition === "rise" ? 40 : 0; to: 0; duration: 380 * Theme.anim; easing.type: Easing.OutCubic }
                                NumberAnimation { target: pageShift; property: "x"; from: Settings.s.uiPageTransition === "side" ? 36 : 0; to: 0; duration: 380 * Theme.anim; easing.type: Easing.OutCubic }
                            }
                        }
                    }

                    NumberAnimation { id: scrollAnim; target: flick; property: "contentY"; duration: 420; easing.type: Easing.OutCubic }

                    // search results
                    ColumnLayout {
                        visible: root.q !== ""
                        anchors.fill: parent
                        anchors.margins: 26
                        anchors.rightMargin: 20
                        spacing: 12

                        Text {
                            text: root.results.length === 0 ? I18n.t("No results") : I18n.count(root.results.length, "%1 result", "%1 results")
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize + 9
                            font.weight: Font.Bold
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.results.length === 0
                                ? I18n.t("Nothing matches \u201c") + root.query.trim() + I18n.t("\u201d. Try a simpler word, like blur, gaps, mouse or clock.")
                                : I18n.t("↑↓ to choose · Enter to open · Esc to clear")
                            wrapMode: Text.Wrap
                            color: Theme.subtext
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSize - 1
                        }

                        ListView {
                            id: resultsView
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 4
                            boundsBehavior: Flickable.StopAtBounds
                            model: root.results
                            currentIndex: root.sel
                            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                            highlightFollowsCurrentItem: true
                            highlightMoveDuration: 140
                            highlight: Rectangle {
                                radius: 12
                                color: Theme.alpha(Theme.primary, 0.16)
                                border.width: 1
                                border.color: Theme.alpha(Theme.primary, 0.5)
                            }

                            delegate: Item {
                                id: res
                                required property var modelData
                                required property int index
                                width: resultsView.width
                                height: resCol.implicitHeight + 18

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 14
                                    spacing: 14

                                    Rectangle {
                                        implicitWidth: 32; implicitHeight: 32; radius: 10
                                        color: Theme.alpha(Theme.primary, res.index === root.sel ? 0.9 : 0.15)
                                        Text {
                                            anchors.centerIn: parent
                                            text: res.modelData.kind === "row" ? root.pages[res.modelData.page].icon
                                                : res.modelData.kind === "section" ? "󰉋" : "󰏗"
                                            color: res.index === root.sel ? Theme.textOnPrimary : Theme.primary
                                            font.family: Theme.font
                                            font.pixelSize: 15
                                        }
                                    }
                                    ColumnLayout {
                                        id: resCol
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text {
                                            Layout.fillWidth: true
                                            textFormat: Text.StyledText
                                            text: root.highlight(res.modelData.label)
                                                + (res.modelData.kind === "page" ? "  <font color='" + Theme.outline + "'>· page</font>"
                                                 : res.modelData.kind === "section" ? "  <font color='" + Theme.outline + "'>· section</font>" : "")
                                            elide: Text.ElideRight
                                            color: Theme.text
                                            font.family: Theme.font
                                            font.pixelSize: Theme.fontSize
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: root.pages[res.modelData.page].name
                                                + (res.modelData.kind === "row" && res.modelData.section ? "  ›  " + res.modelData.section : "")
                                            elide: Text.ElideRight
                                            color: Theme.primary
                                            opacity: 0.85
                                            font.family: Theme.font
                                            font.pixelSize: Theme.fontSize - 3
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            visible: res.modelData.description !== ""
                                            text: res.modelData.description
                                            elide: Text.ElideRight
                                            color: Theme.subtext
                                            font.family: Theme.font
                                            font.pixelSize: Theme.fontSize - 2
                                        }
                                    }
                                    Text {
                                        text: "󰌑"
                                        visible: res.index === root.sel
                                        color: Theme.primary
                                        font.family: Theme.font
                                        font.pixelSize: 14
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: root.sel = res.index
                                    onClicked: root.openResult(res.modelData)
                                }
                            }
                        }
                    }

                    // scroll indicator
                    Rectangle {
                        visible: root.q === "" && flick.contentHeight > flick.height
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        y: flick.y + flick.visibleArea.yPosition * flick.height
                        width: 4
                        height: Math.max(30, flick.visibleArea.heightRatio * flick.height)
                        radius: 2
                        color: Theme.alpha(Theme.primary, flick.moving ? 0.8 : 0.35)
                        Behavior on color { ColorAnimation { duration: 200 } }
                    }
                }
            }
        }
    }
}
