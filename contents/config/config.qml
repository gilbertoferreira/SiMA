import QtQuick
import org.kde.plasma.configuration
import "../ui/Labels.js" as L
ConfigModel {
    ConfigCategory {
        name: L.t("appearance")
        icon: "preferences-desktop-theme"
        source: "config/ConfigGeneral.qml"
    }
    ConfigCategory {
        name: L.t("sensors")
        icon: "utilities-system-monitor"
        source: "config/ConfigSensors.qml"
    }
}
