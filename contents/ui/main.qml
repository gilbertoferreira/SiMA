import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: applet
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.StandardBackground

    fullRepresentation: Dashboard {
        config: Plasmoid.configuration
        foreground: Kirigami.Theme.textColor
        Layout.minimumWidth: 230
        Layout.minimumHeight: minimumContentHeight
        Layout.preferredWidth: 300
        Layout.preferredHeight: implicitHeight
    }
}
