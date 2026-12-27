import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    Layout.fillWidth: true
    spacing: 0

    component Adjustment: RowLayout {
        required property string label
        property alias control: slider
        Layout.fillWidth: true
        SettingsCaption {
            text: parent.label
            Layout.fillWidth: false
            Layout.preferredWidth: Math.max(sizeLabel.advanceWidth, opacityLabel.advanceWidth)
        }
        Slider {
            id: slider
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Accessible.name: parent.label
            stepSize: 1
        }
        SettingsCaption {
            Layout.fillWidth: false
            Layout.minimumWidth: 48
            horizontalAlignment: Text.AlignRight
            text: Math.round(slider.value) + "%"
        }
    }

    TextMetrics { id: sizeLabel; text: qsTr("Size") }
    TextMetrics { id: opacityLabel; text: qsTr("Opacity") }
    Adjustment {
        label: sizeLabel.text
        control.objectName: "bookSize"
        control.from: 25
        control.to: 150
        control.value: backend.bookSize
        control.onMoved: backend.bookSize = Math.round(control.value)
    }
    Adjustment {
        label: opacityLabel.text
        control.objectName: "bookOpacity"
        control.from: 0
        control.to: 100
        control.value: backend.bookOpacity
        control.onMoved: backend.bookOpacity = Math.round(control.value)
    }
}
