import QtQuick
import QtQuick.Controls

Popup {
    id: picker
    objectName: "chestPicker"
    required property var items
    signal selected(var item)
    property var pending: null
    onClosed: {
        if (pending) {
            const item = pending
            pending = null
            Qt.callLater(() => picker.selected(item))
        }
    }
    focus: true
    margins: 8
    padding: 10
    x: (parent.width - width) / 2
    y: -height - parent.height * 0.38 - 6
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
    onOpened: if (items.length) cells.itemAt(0).forceActiveFocus(Qt.TabFocusReason)
    Connections {
        target: picker.parent
        function onVisibleChanged() { if (!picker.parent.visible) picker.close() }
    }
    contentItem: Grid {
        columns: 4
        spacing: 5
        Accessible.name: picker.items.length ? qsTr("Chest") : qsTr("The chest is empty")
        Repeater {
            id: cells
            model: picker.visible ? Math.max(12, picker.items.length) : 0
            Button {
                id: cell
                required property int index
                readonly property var entry: picker.items[index] ?? null
                objectName: entry ? "takeOut" + entry.toggle : ""
                width: 56
                height: 56
                padding: 6
                topInset: 0
                bottomInset: 0
                enabled: !!entry
                Accessible.ignored: !enabled
                Accessible.name: entry?.label ?? ""
                Keys.onReturnPressed: click()
                Keys.onEnterPressed: click()
                KeyNavigation.left: index > 0 ? cells.itemAt(index - 1) : null
                KeyNavigation.up: index >= 4 ? cells.itemAt(index - 4) : null
                KeyNavigation.right: index + 1 < picker.items.length ? cells.itemAt(index + 1) : null
                KeyNavigation.down: index + 4 < picker.items.length ? cells.itemAt(index + 4) : null
                background: Rectangle {
                    radius: 8
                    color: Qt.alpha(theme.accent, cell.down ? 0.25 : cell.hovered ? 0.16 : 0.06)
                    border.color: cell.visualFocus || cell.hovered ? theme.accent : Qt.alpha(theme.accent, 0.16)
                }
                contentItem: Item {
                    Loader {
                        anchors.centerIn: parent
                        active: !!cell.entry
                        sourceComponent: DecorationArt {
                            kind: cell.entry?.key ?? "book"
                            width: Math.min(42, 42 * designWidth / designHeight)
                            height: width * designHeight / designWidth
                        }
                    }
                }
                onClicked: {
                    picker.pending = entry
                    picker.close()
                }
            }
        }
    }
}
