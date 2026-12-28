import QtQuick
import "ShelfSlots.js" as Slots

Item {
    id: placementLayer
    required property ShelfDecoration decoration
    required property bool motionEnabled
    required property ShelfDecoration chest
    signal storeRequested()
    readonly property bool canStore: dragging && decoration !== chest && chest.visible
        && chest.opacity > 0 && chest.width > 0
    // Test against the open silhouette, independent of the animated lid.
    function insideChest(margin) {
        return pointer.x >= chest.x - margin && pointer.x <= chest.x + chest.width + margin
            && pointer.y >= chest.y - chest.height * 0.38 - margin
            && pointer.y <= chest.y + chest.height + margin
    }
    readonly property bool nearChest: canStore && insideChest(Math.min(18, chest.width / 3))
    readonly property bool overChest: canStore && insideChest(0)
    required property Item floorBoard
    required property DictionaryShelf first
    required property DictionaryShelf second
    required property bool showTargets
    signal pressCheck(var mouse)
    visible: decoration.visible
    property bool dragging: false
    property point pointer
    property point start
    property int candidate: -1

    function updatePointer(mouse) {
        pointer = handle.mapToItem(placementLayer, mouse.x, mouse.y)
        if (!dragging && Math.hypot(pointer.x - start.x, pointer.y - start.y) < Qt.styleHints.startDragDistance)
            return
        dragging = true
        let nearest = -1
        let best = Infinity
        for (let i = 0; i < targets.count; ++i) {
            const target = targets.itemAt(i)
            if (!target.visible) continue
            const dx = Math.abs(pointer.x - target.x - target.width / 2)
            const dy = Math.abs(pointer.y - target.y - target.height / 2)
            const distance = dx * dx + dy * dy
            if (dx <= target.board.pitch / 2 && dy <= target.height / 2 + 6 && distance < best) {
                best = distance
                nearest = target.slot
            }
        }
        candidate = nearest
    }

    Repeater {
        id: targets
        model: placementLayer.visible && (placementLayer.dragging || placementLayer.showTargets)
            ? backend.decorationSlotCount(placementLayer.decoration.kind) : 0
        Image {
            required property int index
            readonly property int slot: Slots.id(index)
            readonly property Item board: Slots.isFloor(slot) ? placementLayer.floorBoard
                : Slots.upper(slot) ? placementLayer.second : placementLayer.first
            visible: board.visible && (placementLayer.dragging || slot !== placementLayer.decoration.slot)
                && !(placementLayer.canStore && !placementLayer.decoration.hanging && slot === placementLayer.chest.slot)
            width: Math.min(board.pitch, board.width * 64 / 290,
                            placementLayer.decoration.hanging ? board.spaceBelow : board.boardTop)
            height: width
            x: board.slotCenter(slot, width, true) - width / 2
            y: placementLayer.decoration.hanging ? board.boardBottom : board.boardTop - height
            source: "qrc:/icons/shelf-slot.svg"
            Accessible.ignored: true
            Rectangle {
                anchors.fill: parent
                visible: placementLayer.dragging && placementLayer.candidate === slot
                radius: parent.width / 6
                color: Qt.alpha(theme.accent, 0.25)
                border.color: theme.accent
            }
        }
    }

    DecorationArt {
        visible: placementLayer.dragging
        kind: placementLayer.decoration.kind
        width: placementLayer.decoration.width
        height: placementLayer.decoration.height
        x: placementLayer.pointer.x - width / 2
        y: placementLayer.pointer.y - height / 2
        opacity: placementLayer.overChest ? 0.5 : 0.75
        scale: placementLayer.overChest ? 0.65 : 1
        Behavior on scale {
            enabled: placementLayer.motionEnabled && placementLayer.dragging
            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
        }
        Accessible.ignored: true
    }

    function releaseFocusAt(scenePosition) {
        if (handle.activeFocus && !handle.contains(handle.mapFromItem(null, scenePosition)))
            handle.focus = false
    }

    // Observe touch presses as well as the window's mouse events.
    TapHandler {
        parent: placementLayer.Window.window?.contentItem ?? null
        enabled: handle.fan && handle.activeFocus
        onPressedChanged: {
            if (pressed) placementLayer.releaseFocusAt(point.scenePosition)
        }
    }

    MouseArea {
        id: handle
        readonly property bool fan: placementLayer.decoration.kind === "fan"
        activeFocusOnTab: fan
        Accessible.ignored: !fan
        Accessible.role: Accessible.CheckBox
        Accessible.name: qsTr("Fan power")
        Accessible.checked: backend.decorations.fanPower
        Accessible.onPressAction: togglePower()
        function togglePower() {
            if (fan) backend.setDecoration("fanPower", backend.decorations.fanPower ? 0 : 1)
        }
        Keys.onEscapePressed: focus = false
        Keys.onLeftPressed: backend.setDecoration("fanRight", 0)
        Keys.onRightPressed: backend.setDecoration("fanRight", 1)
        Keys.onSpacePressed: event => { if (!event.isAutoRepeat) togglePower() }
        Keys.onReturnPressed: togglePower()
        Rectangle {
            anchors.fill: parent
            visible: handle.fan && handle.activeFocus && !placementLayer.dragging
            color: "transparent"
            radius: 6
            border.color: theme.accent
        }
        x: placementLayer.decoration.x
        y: placementLayer.decoration.y
        width: placementLayer.decoration.width
        height: placementLayer.decoration.height
        preventStealing: true
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        TapHandler {
            enabled: handle.fan
            onDoubleTapped: Qt.callLater(handle.clearFanFocus)
        }
        function clearFanFocus() { focus = false }
        onPressed: mouse => {
            placementLayer.pressCheck(mouse)
            if (!mouse.accepted) return
            placementLayer.start = mapToItem(placementLayer, mouse.x, mouse.y)
            placementLayer.candidate = -1
            placementLayer.dragging = false
        }
        onPositionChanged: mouse => { if (pressed) placementLayer.updatePointer(mouse) }
        onReleased: mouse => {
            if (!placementLayer.dragging) {
                if (fan && contains(Qt.point(mouse.x, mouse.y))) {
                    forceActiveFocus(Qt.MouseFocusReason)
                    togglePower()
                }
                return
            }
            placementLayer.updatePointer(mouse)
            if (placementLayer.overChest)
                placementLayer.storeRequested()
            else if (placementLayer.candidate >= 0)
                backend.setDecoration(placementLayer.decoration.kind + "Slot", placementLayer.candidate)
            placementLayer.dragging = false
        }
        onCanceled: placementLayer.dragging = false
    }
}
