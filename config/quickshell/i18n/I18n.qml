pragma Singleton
import Quickshell
import QtQuick
import "Czech.js" as Czech

Singleton {
    property string preference: "system"
    readonly property var systemLocale: Qt.locale()
    readonly property string language: {
        if (preference === "cs" || preference === "en") return preference;
        return systemLocale.name.split(/[-_]/)[0] === "cs" ? "cs" : "en";
    }
    readonly property var locale: language === "cs" ? Qt.locale("cs_CZ")
        : (systemLocale.name.startsWith("en") ? systemLocale : Qt.locale("en_US"))

    function dateText(date, pattern) {
        if (language === "cs" && (pattern.startsWith("ddd ") || pattern.startsWith("dddd,")))
            pattern = pattern.replace(",", "").replace(" d ", " d. ");
        return date.toLocaleDateString(locale, pattern);
    }

    function searchText(value) {
        return String(value).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
    }

    function count(number, singular, plural) {
        const forms = language === "cs" ? Czech.plurals[singular] : undefined;
        const pattern = forms ? forms[number === 1 ? 0 : number >= 2 && number <= 4 ? 1 : 2]
                              : (number === 1 ? singular : plural);
        return pattern.replace("%1", String(number));
    }

    function t(source) {
        if (language === "cs" && Object.prototype.hasOwnProperty.call(Czech.messages, source))
            return Czech.messages[source];
        return source;
    }
}
