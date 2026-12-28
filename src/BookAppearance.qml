import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    Layout.fillWidth: true
    spacing: 0

    component SlotRow: RowLayout {
        id: row
        required property int number
        required property string label
        Layout.fillWidth: true
        spacing: 4
        SettingsCaption {
            text: row.label
            Layout.fillWidth: false
            Layout.minimumWidth: 56
        }
        Repeater {
            model: backend.shelfSlots
            Button {
                id: choice
                required property int index
                readonly property int slot: (row.number - 1) * backend.shelfSlots + index
                objectName: "bookSlot" + slot
                Layout.fillWidth: true
                Layout.preferredWidth: 40
                Layout.minimumWidth: 0
                text: String(index + 1)
                Accessible.name: row.label + " · " + qsTr("Slot %1").arg(text)
                readonly property bool selected: backend.bookSlot === slot
                Accessible.role: Accessible.RadioButton
                Accessible.checked: selected
                flat: true
                font.bold: selected
                background: Rectangle {
                    implicitHeight: 36
                    radius: 8
                    color: Qt.alpha(theme.accent, choice.selected ? 0.24 : choice.hovered ? 0.14 : 0.05)
                    border.color: choice.visualFocus || choice.selected ? theme.accent : "transparent"
                }
                onClicked: backend.bookSlot = slot
            }
        }
    }

    SlotRow { number: 1; label: qsTr("Shelf 1"); objectName: "bookSlots1" }
    SlotRow { number: 2; label: qsTr("Shelf 2"); objectName: "bookSlots2" }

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
