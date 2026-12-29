import QtQuick
import "ShelfSlots.js" as Slots

Item {
    id: placementLayer
    required property ShelfDecoration decoration
    required property bool motionEnabled
    onMotionEnabledChanged: if (!motionEnabled && decoration?.kind === "vase") decoration.wiggleLeaves(false)
    required property ShelfDecoration chest
    signal storeRequested()
    signal openRequested()
    property bool canSpin: false
    signal spinRequested()
    signal swingRequested()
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
        SlotGuide {
            required property int index
            hanging: placementLayer.decoration.hanging
            slot: Slots.id(index)
            board: Slots.isFloor(slot) ? placementLayer.floorBoard
                : Slots.upper(slot) ? placementLayer.second : placementLayer.first
            visible: board.visible && (placementLayer.dragging || slot !== placementLayer.decoration.slot)
                && !(placementLayer.canStore && !placementLayer.decoration.hanging && slot === placementLayer.chest.slot)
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
        readonly property bool isChest: placementLayer.decoration === placementLayer.chest
        readonly property bool pumpkin: placementLayer.decoration.kind === "pumpkin"
        readonly property bool vase: placementLayer.decoration.kind === "vase"
        readonly property bool egg: placementLayer.decoration.kind === "egg"
        readonly property bool swings: egg || placementLayer.decoration.hanging
        readonly property bool interactive: placementLayer.canSpin || fan || isChest || pumpkin
            || ((vase || swings) && placementLayer.motionEnabled)
        activeFocusOnTab: interactive
        Accessible.ignored: !interactive
        Accessible.role: fan || pumpkin ? Accessible.CheckBox : Accessible.Button
        Accessible.name: placementLayer.decoration.kind === "moon" ? qsTr("Star and moon")
            : placementLayer.decoration.kind === "charm" ? qsTr("Teru Teru")
            : placementLayer.canSpin ? qsTr("Pinwheel") : isChest ? qsTr("Chest") : pumpkin ? qsTr("Carved pumpkin")
            : egg ? qsTr("Easter Egg") : vase ? qsTr("Eucalyptus vase") : qsTr("Fan power")
        Accessible.checked: pumpkin ? backend.decorations.pumpkinLit : fan && backend.decorations.fanPower
        Accessible.onPressAction: activate()
        function activate() {
            if (swings) placementLayer.swingRequested()
            else if (placementLayer.canSpin) placementLayer.spinRequested()
            else if (isChest) placementLayer.openRequested()
            else if (vase && placementLayer.motionEnabled) placementLayer.decoration.wiggleLeaves(true)
            else if (pumpkin) backend.setDecoration("pumpkinLit", backend.decorations.pumpkinLit ? 0 : 1)
            else if (fan) backend.setDecoration("fanPower", backend.decorations.fanPower ? 0 : 1)
        }
        function step(direction) {
            if (fan) backend.setDecoration("fanRight", direction > 0 ? 1 : 0)
            else if (isChest) backend.setDecoration("chestSlot", Slots.adjacent(
                placementLayer.chest.slot, direction, backend.decorationSlotCount("chest"), backend.decorations))
        }
        Keys.onEscapePressed: focus = false
        Keys.onLeftPressed: step(-1)
        Keys.onRightPressed: step(1)
        Keys.onSpacePressed: event => { if (!event.isAutoRepeat) activate() }
        Keys.onReturnPressed: activate()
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
                if (interactive && contains(Qt.point(mouse.x, mouse.y))) {
                    if (fan) forceActiveFocus(Qt.MouseFocusReason)
                    activate()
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
