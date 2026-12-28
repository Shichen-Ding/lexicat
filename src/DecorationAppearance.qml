import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: controls
    required property bool hanging
    readonly property string prefix: hanging ? "moon" : "book"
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
                objectName: controls.prefix + "Slot" + slot
                Layout.fillWidth: true
                Layout.preferredWidth: 40
                Layout.minimumWidth: 0
                text: String(index + 1)
                Accessible.name: row.label + " · " + qsTr("Slot %1").arg(text)
                readonly property bool selected: backend[controls.prefix + "Slot"] === slot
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
                onClicked: backend[controls.prefix + "Slot"] = slot
            }
        }
    }

    SlotRow { number: 1; label: qsTr("Shelf 1"); objectName: controls.prefix + "Slots1" }
    SlotRow { number: 2; label: qsTr("Shelf 2"); objectName: controls.prefix + "Slots2" }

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
        control.objectName: controls.prefix + "Size"
        control.from: 25
        control.to: 150
        control.value: backend[controls.prefix + "Size"]
        control.onMoved: backend[controls.prefix + "Size"] = Math.round(control.value)
    }
    Adjustment {
        label: opacityLabel.text
        control.objectName: controls.prefix + "Opacity"
        control.from: 0
        control.to: 100
        control.value: backend[controls.prefix + "Opacity"]
        control.onMoved: backend[controls.prefix + "Opacity"] = Math.round(control.value)
    }
}
