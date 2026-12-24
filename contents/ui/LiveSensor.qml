import QtQuick
import org.kde.ksysguard.sensors as Sensors

// Sensor::Ready indicates that metadata arrived, not that an actual sample
// arrived. Track the first sample separately so zero is never fabricated.
Sensors.Sensor {
    property bool received: false
    onValueChanged: received = true
    // Plasma temporarily disables the applet while editing/resizing it.
    // KSystemStats keeps the last valid sample during that pause. Do not
    // clear the sample flag on enabledChanged: it would collapse the layout.
    onSensorIdChanged: received = false
}
