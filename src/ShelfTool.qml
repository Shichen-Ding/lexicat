import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: tool
    objectName: "shelfTool"
    required property bool showBooks
    required property bool showMoon
    readonly property int selectedTab: tabs.currentIndex
    parent: Overlay.overlay
    modal: false
    dim: false
    focus: true
    closePolicy: Popup.NoAutoClose
    Shortcut { sequence: "Escape"; enabled: tool.visible; onActivated: tool.close() }
    padding: 12
    width: Math.min(310, parent.width - 16)
    height: Math.min(implicitHeight, parent.height - 16)
    property point location: Qt.point(16, 16)
    x: Math.max(8, Math.min(location.x, parent.width - width - 8))
    y: Math.max(8, Math.min(location.y, parent.height - height - 8))

    component ShelfAxis: RowLayout {
        id: row
        required property bool horizontal
        property bool second: false
        readonly property point position: second ? backend.secondShelfPosition : backend.shelfPosition
        Layout.fillWidth: true
        SettingsCaption {
            Layout.fillWidth: false
            text: row.horizontal ? "X" : "Y"
        }
        Slider {
            id: axis
            objectName: (row.second ? "secondShelfPosition" : "shelfPosition") + (row.horizontal ? "X" : "Y")
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Accessible.name: (row.second ? "2 · " : "1 · ") + (row.horizontal ? qsTr("Shelf horizontal position")
                                            : qsTr("Shelf vertical position"))
            from: 0
            to: row.horizontal ? 120 : 100
            stepSize: 1
            value: row.horizontal ? row.position.x : row.position.y
            onMoved: {
                const point = row.horizontal ? Qt.point(Math.round(value), row.position.y)
                                             : Qt.point(row.position.x, Math.round(value))
                if (row.second) backend.secondShelfPosition = point
                else backend.shelfPosition = point
            }
        }
        SettingsCaption {
            Layout.fillWidth: false
            Layout.minimumWidth: 48
            horizontalAlignment: Text.AlignRight
            text: Math.round(axis.value) + "%"
        }
    }

    contentItem: ColumnLayout {
        spacing: 0
        RowLayout {
            Layout.fillWidth: true
            SettingsCaption {
                text: "⠿  " + qsTr("Shelf position")
                font.bold: true
                Layout.minimumHeight: 36
                verticalAlignment: Text.AlignVCenter
                MouseArea {
                    objectName: "shelfToolHandle"
                    anchors.fill: parent
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    property point offset
                    onPressed: mouse => offset = Qt.point(mouse.x, mouse.y)
                    onPositionChanged: mouse => {
                        if (pressed)
                            tool.location = Qt.point(tool.x + mouse.x - offset.x,
                                                     tool.y + mouse.y - offset.y)
                    }
                }
            }
            Button {
                flat: true
                text: qsTr("Done")
                onClicked: tool.close()
            }
        }
        TabBar {
            id: tabs
            Layout.fillWidth: true
            TabButton { text: qsTr("Shelf 1") }
            TabButton { text: qsTr("Shelf 2") }
            TabButton { text: qsTr("Books"); enabled: tool.showBooks; visible: enabled }
            TabButton { text: qsTr("Moon"); enabled: tool.showMoon; visible: enabled }
            onVisibleChanged: if (visible) currentIndex = 0
        }
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            contentWidth: availableWidth
            clip: true
            ColumnLayout {
                width: parent.width
                spacing: 0
                ShelfAxis { horizontal: true; visible: tabs.currentIndex === 0 }
                ShelfAxis { horizontal: false; visible: tabs.currentIndex === 0 }
                ShelfAxis { horizontal: true; second: true; visible: tabs.currentIndex === 1 }
                ShelfAxis { horizontal: false; second: true; visible: tabs.currentIndex === 1 }
                DecorationAppearance { hanging: tabs.currentIndex === 3; visible: tabs.currentIndex >= 2 }
            }
        }
    }
}
