import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import "../Labels.js" as L

ColumnLayout {
    id: page
    property alias cfg_title: titleField.text
    property alias cfg_showFrequency: freq.checked
    property alias cfg_showCoreTemperature: temp.checked
    property alias cfg_showHistory: history.checked
    property alias cfg_updateSeconds: rate.value
    spacing: 12
    RowLayout {
        Layout.fillWidth: true
        QQC.Label { text: L.t("titleSetting") }
        QQC.TextField { id: titleField; Layout.fillWidth: true; placeholderText: L.t("title") }
    }
    RowLayout {
        QQC.Label { text: L.t("interval") }
        QQC.SpinBox { id: rate; from: 1; to: 60; value: 2; editable: true }
    }
    QQC.CheckBox { id: freq; text: L.t("frequency") }
    QQC.CheckBox { id: temp; text: L.t("coreTemp") }
    QQC.CheckBox { id: history; text: L.t("history") }
    Item { Layout.fillHeight: true }
}
