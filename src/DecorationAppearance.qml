import QtQuick
import "ShelfSlots.js" as Slots
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: controls
    required property string prefix
    Layout.fillWidth: true
    spacing: 0

    component Direction: Button {
        id: direction
        required property bool rightFacing
        objectName: rightFacing ? "fanRight" : "fanLeft"
        readonly property bool selected: rightFacing === backend.decorations.fanRight
        Accessible.name: rightFacing ? qsTr("Face right") : qsTr("Face left")
        Accessible.checked: selected
        Accessible.role: Accessible.RadioButton
        Layout.preferredWidth: 42
        padding: 0
        contentItem: Label {
            text: direction.rightFacing ? "→" : "←"
            color: direction.selected ? theme.accent : "#c9c9d2"
            font.pixelSize: 20
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            implicitHeight: 36
            radius: 8
            color: Qt.alpha(theme.accent, direction.selected ? 0.24 : direction.hovered ? 0.14 : 0.05)
            border.color: direction.visualFocus || direction.selected ? theme.accent : "transparent"
        }
        onClicked: backend.setDecoration("fanRight", rightFacing ? 1 : 0)
    }

    Loader {
        Layout.fillWidth: true
        active: controls.prefix === "fan"
        visible: active
        sourceComponent: RowLayout {
            Switch {
                objectName: "fanPower"
                Layout.fillWidth: true
                text: qsTr("Power")
                checked: backend.decorations.fanPower
                onToggled: backend.setDecoration("fanPower", checked ? 1 : 0)
            }
            Direction { rightFacing: false }
            Direction { rightFacing: true }
        }
    }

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
                readonly property int slot: Slots.id(row.number - 1, index)
                objectName: controls.prefix + "Slot" + slot
                Layout.fillWidth: true
                Layout.preferredWidth: 40
                Layout.minimumWidth: 0
                horizontalPadding: 1
                text: String(index + 1)
                Accessible.name: row.label + " · " + qsTr("Slot %1").arg(text)
                readonly property bool selected: backend.decorations[controls.prefix + "Slot"] === slot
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
                onClicked: backend.setDecoration(controls.prefix + "Slot", slot)
            }
        }
    }

    SlotRow { number: 1; label: qsTr("Shelf 1"); objectName: controls.prefix + "Slots1" }
    SlotRow { number: 2; label: qsTr("Shelf 2"); objectName: controls.prefix + "Slots2" }
    SlotRow {
        number: 3
        label: qsTr("Floor")
        objectName: controls.prefix + "Slots3"
        visible: backend.canStandOnFloor(controls.prefix)
    }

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
        control.value: backend.decorations[controls.prefix + "Size"]
        control.onMoved: backend.setDecoration(controls.prefix + "Size", Math.round(control.value))
    }
    Adjustment {
        label: opacityLabel.text
        control.objectName: controls.prefix + "Opacity"
        control.from: 0
        control.to: 100
        control.value: backend.decorations[controls.prefix + "Opacity"]
        control.onMoved: backend.setDecoration(controls.prefix + "Opacity", Math.round(control.value))
    }

    RowLayout {
        visible: controls.prefix === "clock"
        Layout.fillWidth: true
        SettingsCaption { text: qsTr("Clock colour") }
        Repeater {
            model: controls.prefix === "clock" ? backend.clockColors : []
            Button {
                id: swatch
                required property int index
                required property string modelData
                objectName: "clockColor" + index
                readonly property bool selected: backend.decorations.clockColor === index
                Accessible.role: Accessible.RadioButton
                Accessible.checked: selected
                Accessible.name: [qsTr("Teal"), qsTr("Lavender"), qsTr("Rose"), qsTr("Peach")][index]
                implicitWidth: 32
                implicitHeight: 36
                onClicked: backend.setDecoration("clockColor", index)
                background: Rectangle {
                    radius: 16
                    color: "transparent"
                    border.color: swatch.visualFocus ? theme.accent : "transparent"
                    Rectangle {
                        anchors.centerIn: parent
                        width: 24
                        height: width
                        radius: 12
                        color: swatch.modelData
                        Label {
                            anchors.centerIn: parent
                            text: "✓"
                            color: "#242128"
                            visible: swatch.selected
                        }
                    }
                }
            }
        }
    }
}
