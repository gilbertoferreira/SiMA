import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors
import "../Labels.js" as L
import "../Metrics.js" as M

ColumnLayout {
    id: page
    property alias cfg_automaticCores: auto.checked
    property string cfg_graphSensors: "[]"
    property string cfg_extraSensors: JSON.stringify(M.basic)
    property bool editingGraph: false
    property var catalog: []
    property var selected: M.parse(editingGraph ? cfg_graphSensors : cfg_extraSensors)
    property var results: {
        var term=search.text.toLocaleLowerCase().trim()
        return catalog.filter(function(a) {
            return (!term || (a.path+" "+a.id).toLocaleLowerCase().indexOf(term)>=0)
        })
    }
    readonly property bool canEdit: !editingGraph || !auto.checked
    spacing: 8

    function commit(list) {
        var raw=JSON.stringify(M.parse(list))
        if(editingGraph) cfg_graphSensors=raw; else cfg_extraSensors=raw
    }
    function add(id) {
        id=id.trim()
        if(!canEdit || !id || selected.some(function(a){return a.id===id})) return
        commit(selected.concat([{id:id,label:""}]))
    }
    function change(index,label) {
        var list=selected.slice()
        list[index]={id:list[index].id,label:label}
        commit(list)
    }
    function remove(index) { var list=selected.slice(); list.splice(index,1); commit(list) }
    function move(index,delta) {
        var list=selected.slice(), to=index+delta
        if(to<0||to>=list.length) return
        var a=list[index]; list[index]=list[to]; list[to]=a; commit(list)
    }
    function displayName(id) {
        if(M.basic.indexOf(id)>=0) return L.t(M.names[M.basic.indexOf(id)])
        for(var i=0;i<catalog.length;i++) if(catalog[i].id===id) return catalog[i].label
        return id
    }
    function reload() {
        try { catalog=M.flatten(tree) } catch(e) { console.warn("Advanced monitor: sensor catalog:",e); catalog=[] }
    }
    Sensors.SensorTreeModel { id: tree }
    Timer { id: refreshTimer; interval: 250; onTriggered: page.reload() }
    Connections {
        target: tree
        ignoreUnknownSignals: true
        function onModelReset() { refreshTimer.restart() }
        function onRowsInserted() { refreshTimer.restart() }
        function onRowsRemoved() { refreshTimer.restart() }
        function onDataChanged() { refreshTimer.restart() }
    }
    Component.onCompleted: refreshTimer.start()

    QQC.CheckBox { id: auto; text: L.t("autoCores"); checked: true }
    QQC.TabBar {
        Layout.fillWidth: true
        onCurrentIndexChanged: page.editingGraph=currentIndex===0
        Component.onCompleted: currentIndex=1
        QQC.TabButton { text: L.t("graph") }
        QQC.TabButton { text: L.t("extra") }
    }
    QQC.Label {
        Layout.fillWidth: true
        visible: !page.canEdit
        text: L.t("autoNote")
        wrapMode: Text.WordWrap
    }
    RowLayout {
        Layout.fillWidth: true
        QQC.Label { text: L.t("selected")+" ("+page.selected.length+")"; Layout.fillWidth: true }
        QQC.Button { visible: !page.editingGraph; text: L.t("defaultPreset"); onClicked: page.commit(M.basic) }
        QQC.Button { visible: !page.editingGraph; text: L.t("advancedPreset"); onClicked: page.commit(M.advanced(page.catalog)) }
        QQC.Button { text: L.t("clear"); enabled: page.canEdit; onClicked: page.commit([]) }
    }
    QQC.ScrollView {
        Layout.fillWidth: true
        Layout.preferredHeight: 155
        clip: true
        ListView {
            id: selectedList
            model: page.selected
            spacing: 2
            delegate: RowLayout {
                id: row
                required property int index
                required property var modelData
                width: selectedList.width
                enabled: page.canEdit
                QQC.TextField {
                    Layout.fillWidth: true
                    text: row.modelData.label
                    placeholderText: page.displayName(row.modelData.id)
                    onEditingFinished: page.change(row.index,text)
                    QQC.ToolTip.text: row.modelData.id
                    QQC.ToolTip.visible: hovered
                }
                QQC.ToolButton { text: "↑"; enabled: row.index>0; onClicked: page.move(row.index,-1) }
                QQC.ToolButton { text: "↓"; enabled: row.index<page.selected.length-1; onClicked: page.move(row.index,1) }
                QQC.ToolButton { text: "×"; onClicked: page.remove(row.index) }
            }
        }
    }
    QQC.Label { text: L.t("available")+" ("+page.catalog.length+")" }
    RowLayout {
        Layout.fillWidth: true
        QQC.TextField { id: search; Layout.fillWidth: true; placeholderText: L.t("search") }
        QQC.Button { text: L.t("refresh"); onClicked: page.reload() }
    }
    QQC.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 100
        clip: true
        ListView {
            id: availableList
            model: page.results
            delegate: QQC.ItemDelegate {
                id: candidate
                required property var modelData
                width: availableList.width
                enabled: page.canEdit && !page.selected.some(function(a){return a.id===candidate.modelData.id})
                onClicked: page.add(modelData.id)
                contentItem: ColumnLayout {
                    spacing: 1
                    QQC.Label { Layout.fillWidth: true; text: candidate.modelData.path; elide: Text.ElideRight }
                    QQC.Label { Layout.fillWidth: true; text: candidate.modelData.id; opacity: 0.65; font.pointSize: 8; elide: Text.ElideRight }
                }
            }
            QQC.Label {
                visible: page.results.length===0
                anchors.centerIn: parent
                width: parent.width-16
                text: L.t("noResults")
                wrapMode: Text.WordWrap
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        QQC.TextField {
            id: manual
            Layout.fillWidth: true
            placeholderText: L.t("manual")
            enabled: page.canEdit
            onAccepted: {page.add(text);text=""}
        }
        QQC.Button { text: L.t("add"); enabled: page.canEdit && manual.text.trim().length>0; onClicked: { page.add(manual.text); manual.text="" } }
    }
}
