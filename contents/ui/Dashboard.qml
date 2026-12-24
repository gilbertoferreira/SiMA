import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors
import "Labels.js" as L
import "Metrics.js" as M

Item {
    id: root
    property var config
    property color foreground: "#e4e4e4"
    readonly property int rate: Math.max(1, Math.min(60, Number(config.updateSeconds)||2))*1000
    // Remember hardware topology across temporary sensor pauses. A stable
    // integer also avoids recreating all graph delegates on identical updates.
    property int detectedCoreCount: 0
    readonly property var graphRows: config.automaticCores ? M.graphRows(true, detectedCoreCount, "") : M.parse(config.graphSensors)
    readonly property var extraRows: M.parse(config.extraSensors)
    readonly property color subtle: Qt.rgba(foreground.r,foreground.g,foreground.b,0.6)
    readonly property color gridColor: Qt.rgba(foreground.r,foreground.g,foreground.b,0.19)
    property var history: []
    implicitWidth: 300
    implicitHeight: column.implicitHeight + 16
    readonly property real minimumContentHeight: Math.max(16, implicitHeight - (graphRows.length > 0 ? 42 : 0))

    function rememberCoreCount() {
        if (!countSensor.received || countSensor.status !== 2) return
        var n = Math.floor(Number(countSensor.value))
        if (isFinite(n) && n > 0) detectedCoreCount = Math.min(n, 512)
    }

    LiveSensor {
        id: countSensor
        sensorId: "cpu/all/coreCount"
        updateRateLimit: 10000
        onValueChanged: root.rememberCoreCount()
        onReceivedChanged: root.rememberCoreCount()
        onStatusChanged: root.rememberCoreCount()
        Component.onCompleted: root.rememberCoreCount()
    }
    LiveSensor {
        id: overallSensor
        sensorId: "cpu/all/usage"
        enabled: root.config.showHistory
        updateRateLimit: root.rate
    }

    // Exactly one subscription per displayed graph metric; delegates share samples.
    ListModel { id: samples }
    function resetSamples() {
        samples.clear()
        for (var i=0;i<graphRows.length;i++) {
            var row=graphRows[i], cpu=M.coreIndex(row.id)
            var label=row.label || (cpu>=0 ? L.t("core")+" "+(cpu+1)+" "+L.t("usage") : row.id)
            samples.append({loadValue:-1,loadText:"—",frequencyText:"—",temperatureText:"—",sensorLabel:label})
        }
    }
    onGraphRowsChanged: resetSamples()
    Component.onCompleted: { if (samples.count!==graphRows.length) resetSamples() }
    Item {
        visible: false
        Repeater {
            model: root.graphRows
            delegate: Item {
                id: subscriber
                required property int index
                required property var modelData
                readonly property int cpu: M.coreIndex(modelData.id)
                function sync() {
                    if (index<0 || index>=samples.count) return
                    var v=usage.status===2 && usage.received ? M.percent(usage.value) : -1
                    var label=modelData.label || (cpu>=0 ? L.t("core")+" "+(cpu+1)+" "+L.t("usage") : (usage.name||modelData.id))
                    samples.set(index,{loadValue:v,loadText:M.pctText(v),frequencyText:M.sensorText(freq),temperatureText:M.sensorText(temp),sensorLabel:label})
                }
                LiveSensor {
                    id: usage
                    sensorId: subscriber.modelData.id
                    updateRateLimit: root.rate
                    onValueChanged: subscriber.sync()
                    onReceivedChanged: subscriber.sync()
                    onStatusChanged: subscriber.sync()
                }
                LiveSensor {
                    id: freq
                    sensorId: subscriber.cpu>=0 ? "cpu/cpu"+subscriber.cpu+"/frequency" : ""
                    enabled: subscriber.cpu>=0 && root.config.showFrequency
                    updateRateLimit: root.rate
                    onValueChanged: subscriber.sync()
                    onReceivedChanged: subscriber.sync()
                    onStatusChanged: subscriber.sync()
                }
                LiveSensor {
                    id: temp
                    sensorId: subscriber.cpu>=0 ? "cpu/cpu"+subscriber.cpu+"/temperature" : ""
                    enabled: subscriber.cpu>=0 && root.config.showCoreTemperature
                    updateRateLimit: root.rate
                    onValueChanged: subscriber.sync()
                    onReceivedChanged: subscriber.sync()
                    onStatusChanged: subscriber.sync()
                }
                Component.onCompleted: Qt.callLater(sync)
            }
        }
    }

    Timer {
        interval: root.rate
        running: root.config.showHistory && root.enabled
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var v=overallSensor.status===2 && overallSensor.received ? M.percent(overallSensor.value) : -1
            if (v>=0) root.history=root.history.slice(-59).concat([v])
        }
    }
    onHistoryChanged: spark.requestPaint()
    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 8
        spacing: 4
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: root.config.title || L.t("title")
                color: root.foreground
                font.pointSize: root.config.title ? 12 : 15
                font.bold: !root.config.title
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: !root.config.title
                text: L.t("subtitle")
                color: root.subtle
                font.pointSize: 9
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
            }
        }
        Item {
            Layout.fillWidth: true
            id: barChart
            Layout.minimumHeight: 72
            Layout.preferredHeight: 114
            Layout.fillHeight: true
            visible: root.graphRows.length>0
            Repeater {
                model: 5
                delegate: Item {
                    required property int index
                    width: parent.width
                    height: 1
                    y: 8 + index * (parent.height-17)/4
                    Text {
                        width: 30
                        anchors.right: line.left
                        anchors.rightMargin: 4
                        anchors.verticalCenter: line.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: (100-index*25)+"%"
                        color: root.subtle
                        font.pointSize: 8
                    }
                    Rectangle {
                        id: line
                        x: 37
                        width: Math.max(0,parent.width-x)
                        height: 1
                        color: root.gridColor
                    }
                }
            }
            Item {
                anchors.left: parent.left
                anchors.leftMargin: 37
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 8
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 9
                Repeater {
                    model: samples
                    delegate: Item {
                        required property int index
                        required property real loadValue
                        width: parent.width/Math.max(1,samples.count)
                        height: parent.height
                        x: index*width
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            width: Math.max(1,parent.width-2)
                            height: loadValue<0 ? 0 : parent.height*loadValue/100
                            color: M.color(index)
                        }
                    }
                }
            }
        }
        Text {
            Layout.fillWidth: true
            visible: root.graphRows.length===0
            text: L.t("waiting")
            color: root.subtle
            wrapMode: Text.WordWrap
        }
        Repeater {
            model: samples
            delegate: RowLayout {
                id: legend
                required property int index
                required property string loadText
                required property string frequencyText
                required property string temperatureText
                required property string sensorLabel
                Layout.fillWidth: true
                spacing: 5
                Rectangle { Layout.preferredWidth: 4; Layout.preferredHeight: Math.max(14,legend.implicitHeight); color: M.color(legend.index) }
                Text {
                    text: legend.sensorLabel
                    color: root.foreground
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    font.pointSize: 9
                }
                Text { visible: root.config.showFrequency && M.coreIndex(root.graphRows[legend.index] ? root.graphRows[legend.index].id : "")>=0; text: legend.frequencyText; color: root.subtle; font.pointSize: 8 }
                Text { visible: root.config.showCoreTemperature && M.coreIndex(root.graphRows[legend.index] ? root.graphRows[legend.index].id : "")>=0; text: legend.temperatureText; color: root.subtle; font.pointSize: 8 }
                Text { text: legend.loadText; color: root.foreground; font.pointSize: 9; horizontalAlignment: Text.AlignRight; Layout.minimumWidth: 44 }
            }
        }
        Text { visible: root.config.showHistory; text: L.t("historyLabel"); color: root.subtle; font.pointSize: 8 }
        Canvas {
            id: spark
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            visible: root.config.showHistory
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onVisibleChanged: requestPaint()
            onPaint: {
                var ctx=getContext("2d"), a=root.history
                ctx.clearRect(0,0,width,height)
                ctx.strokeStyle=root.gridColor
                ctx.beginPath(); ctx.moveTo(0,height/2); ctx.lineTo(width,height/2); ctx.stroke()
                if(a.length<2) return
                ctx.strokeStyle="#2682db"; ctx.lineWidth=2; ctx.beginPath()
                for(var i=0;i<a.length;i++) {
                    var x=width*(59-a.length+1+i)/59
                    var y=height*(1-a[i]/100)
                    if(i===0) ctx.moveTo(x,y); else ctx.lineTo(x,y)
                }
                ctx.stroke()
            }
        }
        Repeater {
            model: root.extraRows
            delegate: RowLayout {
                id: extra
                required property var modelData
                Layout.fillWidth: true
                spacing: 8
                LiveSensor {
                    id: metric
                    sensorId: extra.modelData.id
                    updateRateLimit: root.rate
                }
                Text {
                    Layout.fillWidth: true
                    text: extra.modelData.label || (M.basic.indexOf(extra.modelData.id)>=0 ? L.t(M.names[M.basic.indexOf(extra.modelData.id)]) : (metric.name || extra.modelData.id))
                    color: root.foreground
                    font.pointSize: 9
                    elide: Text.ElideRight
                }
                Text {
                    Layout.maximumWidth: Math.max(70, root.width*0.48)
                    text: M.sensorText(metric)
                    color: root.foreground
                    font.pointSize: 9
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignRight
                    QQC.ToolTip.visible: valueMouse.containsMouse
                    QQC.ToolTip.text: text
                    MouseArea { id: valueMouse; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton }
                }
            }
        }
        Item {
            Layout.fillHeight: true
            visible: root.graphRows.length === 0
        }
    }
}
