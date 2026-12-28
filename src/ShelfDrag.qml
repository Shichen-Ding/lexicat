import QtQuick

Item {
    id: placementLayer
    required property ShelfBooks books
    required property DictionaryShelf first
    required property DictionaryShelf second
    required property bool editing
    signal pressCheck(var mouse)
    visible: books.visible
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
            const dx = Math.abs(pointer.x - target.x - target.width / 2)
            const dy = Math.abs(pointer.y - target.y - target.height / 2)
            const distance = dx * dx + dy * dy
            if (dx <= target.board.pitch / 2 && dy <= target.height / 2 + 6 && distance < best) {
                best = distance
                nearest = i
            }
        }
        candidate = nearest
    }

    Repeater {
        id: targets
        model: placementLayer.visible && (placementLayer.dragging || placementLayer.editing) ? backend.shelfSlots * 2 : 0
        Image {
            required property int index
            readonly property DictionaryShelf board: index < backend.shelfSlots ? placementLayer.first : placementLayer.second
            visible: placementLayer.dragging || index !== backend.bookSlot
            width: Math.min(board.pitch, board.width * 64 / 290)
            height: width
            x: board.slotCenter(index, width) - width / 2
            y: board.boardTop - height
            source: "qrc:/icons/shelf-slot.svg"
            Accessible.ignored: true
            Rectangle {
                anchors.fill: parent
                visible: placementLayer.dragging && placementLayer.candidate === index
                radius: parent.width / 6
                color: Qt.alpha(theme.accent, 0.25)
                border.color: theme.accent
            }
        }
    }

    Image {
        visible: placementLayer.dragging
        source: visible ? placementLayer.books.source : ""
        sourceSize: placementLayer.books.sourceSize
        width: placementLayer.books.width
        height: placementLayer.books.height
        x: placementLayer.pointer.x - width / 2
        y: placementLayer.pointer.y - height / 2
        opacity: 0.75
        Accessible.ignored: true
    }

    MouseArea {
        id: handle
        x: placementLayer.books.x
        y: placementLayer.books.y
        width: placementLayer.books.width
        height: placementLayer.books.height
        preventStealing: true
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        onPressed: mouse => {
            placementLayer.pressCheck(mouse)
            if (!mouse.accepted) return
            placementLayer.start = mapToItem(placementLayer, mouse.x, mouse.y)
            placementLayer.candidate = -1
            placementLayer.dragging = false
        }
        onPositionChanged: mouse => { if (pressed) placementLayer.updatePointer(mouse) }
        onReleased: mouse => {
            if (!placementLayer.dragging) return
            placementLayer.updatePointer(mouse)
            if (placementLayer.candidate >= 0)
                backend.bookSlot = placementLayer.candidate
            placementLayer.dragging = false
        }
        onCanceled: placementLayer.dragging = false
    }
}
