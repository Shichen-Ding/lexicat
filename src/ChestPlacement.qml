import QtQuick
import QtQuick.Controls
import "ShelfSlots.js" as Slots

Popup {
    id: placement
    objectName: "chestPlacement"
    required property Item first
    required property Item second
    required property Item floorBoard
    property var entry: null
    readonly property bool hanging: entry && !backend.canStandOnFloor(entry.key)
    signal chosen(var item, int slot)
    modal: true
    dim: false
    focus: true
    padding: 0
    width: parent.sceneWidth
    height: parent.height
    background: Item {}
    enter: Transition {}
    exit: Transition {}
    function choose(slot) {
        const item = entry
        close()
        chosen(item, slot)
    }
    onClosed: entry = null
    onOpened: {
        for (let i = 0; i < guides.count; ++i) {
            const guide = guides.itemAt(i)
            if (guide.visible) {
                Qt.callLater(() => { if (placement.visible && guide) guide.button.forceActiveFocus(Qt.TabFocusReason) })
                return
            }
        }
        close()
    }
    contentItem: Item {
        MouseArea { anchors.fill: parent; onClicked: placement.close() }
        Repeater {
            id: guides
            model: placement.entry ? backend.decorationSlotCount(placement.entry.key) : 0
            SlotGuide {
                id: guide
                required property int index
                property alias button: target
                slot: Slots.id(index)
                board: Slots.isFloor(slot) ? placement.floorBoard
                    : Slots.upper(slot) ? placement.second : placement.first
                hanging: placement.hanging
                visible: board.visible && width > 0 && !placement.parent.occupied(slot, hanging)
                Button {
                    id: target
                    objectName: "placeSlot" + guide.slot
                    anchors.fill: parent
                    topInset: 0
                    bottomInset: 0
                    Accessible.name: (Slots.isFloor(guide.slot) ? qsTr("Floor")
                        : Slots.upper(guide.slot) ? qsTr("Shelf 2") : qsTr("Shelf 1"))
                        + " · " + qsTr("Slot %1").arg(Slots.column(guide.slot) + 1)
                    Keys.onReturnPressed: click()
                    Keys.onEnterPressed: click()
                    background: Rectangle {
                        radius: width / 6
                        color: Qt.alpha(theme.accent, target.hovered || target.visualFocus ? 0.24 : 0.07)
                        border.color: theme.accent
                    }
                    onClicked: placement.choose(guide.slot)
                }
            }
        }
    }
}
